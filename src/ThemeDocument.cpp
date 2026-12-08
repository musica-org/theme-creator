#include "src/ThemeDocument.h"

#include "app/Themes.h"

#include <QColor>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QSaveFile>

#include <cmath>

namespace {

const QString kDarkFile = QStringLiteral(":/qt/qml/Musica/ui/themes/dark.json");
const QString kUserPrefix = QStringLiteral("user/");
const QString kDetails = QStringLiteral("details");

// A value as JSON text ("#ff8800" with its quotes, 12, true).
QByteArray jsonText(const QJsonValue &value)
{
    const QByteArray array = QJsonDocument(QJsonArray{value}).toJson(QJsonDocument::Compact);
    return array.mid(1, array.size() - 2);
}

QJsonObject readJson(const QString &file)
{
    QFile f(file);
    if (!f.open(QIODevice::ReadOnly))
        return {};
    return QJsonDocument::fromJson(f.readAll()).object();
}

// Colours Musica draws on top of each other, and the contrast each needs
// (WCAG 2: 4.5 for text, 3 for icons, bars and other shapes).
struct Pair
{
    const char *front;
    const char *back;
    double needed;
};
const Pair kPairs[] = {
    {"textPrimary", "background", 4.5},   {"textPrimary", "surface", 4.5},
    {"textPrimary", "surfaceHigh", 4.5},  {"textSecondary", "background", 4.5},
    {"textSecondary", "surface", 4.5},    {"textOnAccent", "accent", 4.5},
    {"fieldText", "field", 4.5},          {"errorText", "background", 4.5},
    {"fieldPlaceholder", "field", 3},     {"icon", "background", 3},
    {"icon", "surface", 3},               {"iconWindow", "surface", 3},
    {"iconActive", "surface", 3},         {"fieldIcon", "field", 3},
    {"checkmark", "checkbox", 3},         {"accent", "background", 3},
    {"accent", "surface", 3},             {"error", "background", 3},
};

double luminance(const QColor &c)
{
    const auto channel = [](double v) { return v <= 0.04045 ? v / 12.92 : std::pow((v + 0.055) / 1.055, 2.4); };
    return 0.2126 * channel(c.redF()) + 0.7152 * channel(c.greenF()) + 0.0722 * channel(c.blueF());
}

// `front` over `back` (see-through colours blended in), as an opaque colour.
QColor over(const QColor &front, const QColor &back)
{
    const double a = front.alphaF();
    return QColor::fromRgbF(float(front.redF() * a + back.redF() * (1 - a)),
                            float(front.greenF() * a + back.greenF() * (1 - a)),
                            float(front.blueF() * a + back.blueF() * (1 - a)));
}

} // namespace

ThemeDocument::ThemeDocument(Themes *themes, QObject *parent) : QObject(parent), m_themes(themes)
{
    m_defaults = m_themes->valuesOf(QStringLiteral("dark"));

    // dark.json's sections and keys in the order they're written (QJsonObject
    // sorts them), so the editor and saved files follow the same order.
    QFile f(kDarkFile);
    const QString text = f.open(QIODevice::ReadOnly) ? QString::fromUtf8(f.readAll()) : QString();
    static const QRegularExpression section(QStringLiteral("\"(\\w+)\"\\s*:\\s*\\{([^}]*)\\}"));
    static const QRegularExpression key(QStringLiteral("\"(\\w+)\"\\s*:"));
    for (auto s = section.globalMatch(text); s.hasNext();) {
        const auto m = s.next();
        QStringList keys;
        for (auto k = key.globalMatch(m.captured(2)); k.hasNext();) {
            const QString name = k.next().captured(1);
            keys.append(name);
            m_sectionOf.insert(name, m.captured(1));
        }
        m_sections.append(QVariantMap{{QStringLiteral("name"), m.captured(1)},
                                      {QStringLiteral("keys"), keys}});
    }
    newTheme(QStringLiteral("dark"));
}

void ThemeDocument::setBase(const QString &base)
{
    if (base == m_base)
        return;
    m_base = base;
    // Changes equal to the new base's values aren't changes any more.
    const QVariantMap baseNow = baseValues();
    for (const QString &k : m_changes.keys())
        if (toValue(k, QJsonValue::fromVariant(m_changes.value(k))) == baseNow.value(k))
            m_changes.remove(k);
    touch();
}

void ThemeDocument::setName(const QString &name)
{
    if (name == m_name)
        return;
    m_name = name;
    touch();
}

void ThemeDocument::setAuthor(const QString &author)
{
    if (author == m_author)
        return;
    m_author = author;
    touch();
}

void ThemeDocument::setDescription(const QString &description)
{
    if (description == m_description)
        return;
    m_description = description;
    touch();
}

void ThemeDocument::touch()
{
    setModified(true);
    emit changed();
}

void ThemeDocument::setModified(bool modified)
{
    if (modified == m_modified)
        return;
    m_modified = modified;
    emit modifiedChanged();
}

QVariantMap ThemeDocument::baseValues() const
{
    QVariantMap values = m_themes->valuesOf(m_base);
    if (values.isEmpty())
        values = m_themes->valuesOf(kUserPrefix + m_base); // "extends": "mine" for user/mine
    return values.isEmpty() ? m_defaults : values;
}

QVariantMap ThemeDocument::values() const
{
    QVariantMap values = baseValues();
    for (auto it = m_changes.cbegin(); it != m_changes.cend(); ++it) {
        const QVariant v = toValue(it.key(), QJsonValue::fromVariant(*it));
        if (v.isValid())
            values.insert(it.key(), v);
    }
    return values;
}

QVariantMap ThemeDocument::contrast() const
{
    const QVariantMap v = values();
    const QColor window = v.value(QStringLiteral("background")).value<QColor>();
    QVariantMap out;
    for (const Pair &p : kPairs) {
        const QString front = QString::fromLatin1(p.front), back = QString::fromLatin1(p.back);
        if (!m_changes.contains(front) && !m_changes.contains(back))
            continue; // the base theme's own choice: not this theme's problem
        const QColor b = over(v.value(back).value<QColor>(), window);
        const QColor f = over(v.value(front).value<QColor>(), b);
        const double l1 = luminance(f), l2 = luminance(b);
        const double ratio = (std::max(l1, l2) + 0.05) / (std::min(l1, l2) + 0.05);
        if (ratio >= p.needed)
            continue;
        // Listed under the colours this theme changed.
        for (const auto &[key, against] : {std::pair{front, back}, std::pair{back, front}}) {
            if (!m_changes.contains(key))
                continue;
            QVariantList list = out.value(key).toList();
            list.append(QVariantMap{{QStringLiteral("against"), against},
                                    {QStringLiteral("ratio"), std::floor(ratio * 10) / 10},
                                    {QStringLiteral("needed"), p.needed}});
            out.insert(key, list);
        }
    }
    return out;
}

QVariant ThemeDocument::toValue(const QString &key, const QJsonValue &value) const
{
    const auto def = m_defaults.constFind(key);
    if (def == m_defaults.cend()) // a layout detail: a number
        return key.contains(QLatin1Char('.')) && value.isDouble() ? QVariant(value.toDouble()) : QVariant();
    switch (def->metaType().id()) {
    case QMetaType::QColor: {
        const QColor c = QColor::fromString(value.toString());
        return value.isString() && c.isValid() ? QVariant(c) : QVariant();
    }
    case QMetaType::QString: return value.isString() ? QVariant(value.toString()) : QVariant();
    case QMetaType::Bool: return value.isBool() ? QVariant(value.toBool()) : QVariant();
    default: return value.isDouble() ? QVariant(value.toDouble()) : QVariant();
    }
}

void ThemeDocument::newTheme(const QString &baseId)
{
    // Ids of user themes are "user/<name>"; a theme extends them by name.
    m_base = baseId.startsWith(kUserPrefix) ? baseId.mid(kUserPrefix.size()) : baseId;
    m_name = tr("my theme");
    m_author.clear();
    m_description.clear();
    m_changes.clear();
    m_extraSection.clear();
    if (!m_file.isEmpty()) {
        m_file.clear();
        emit fileChanged();
    }
    setModified(false);
    emit changed();
}

QString ThemeDocument::open(const QString &themeId)
{
    QVariantMap entry;
    for (const QVariant &t : m_themes->themes())
        if (t.toMap().value(QStringLiteral("id")).toString() == themeId)
            entry = t.toMap();
    if (entry.isEmpty())
        return tr("there's no theme “%1”").arg(themeId);
    if (entry.value(QStringLiteral("builtIn")).toBool()) {
        newTheme(themeId);
        m_name = tr("%1 (my version)").arg(entry.value(QStringLiteral("name")).toString());
        emit changed();
        return {};
    }

    const QString file = entry.value(QStringLiteral("file")).toString();
    QFile f(file);
    if (!f.open(QIODevice::ReadOnly))
        return tr("couldn't open %1: %2").arg(file, f.errorString());
    QJsonParseError error;
    const QJsonDocument doc = QJsonDocument::fromJson(f.readAll(), &error);
    if (!doc.isObject())
        return tr("%1 isn't a theme: %2").arg(file, error.errorString());
    const QJsonObject json = doc.object();

    m_base = json.value(QStringLiteral("extends")).toString(QStringLiteral("dark"));
    m_name = json.value(QStringLiteral("name")).toString(entry.value(QStringLiteral("name")).toString());
    m_author = json.value(QStringLiteral("author")).toString();
    m_description = json.value(QStringLiteral("description")).toString();
    m_changes.clear();
    m_extraSection.clear();
    for (auto s = json.begin(); s != json.end(); ++s) {
        if (!s->isObject())
            continue;
        const QJsonObject section = s->toObject();
        for (auto k = section.begin(); k != section.end(); ++k) {
            m_changes.insert(k.key(), k->toVariant());
            if (!m_sectionOf.contains(k.key()) && s.key() != kDetails)
                m_extraSection.insert(k.key(), s.key());
        }
    }
    m_file = file;
    emit fileChanged();
    setModified(false);
    emit changed();
    return {};
}

QString ThemeDocument::setValue(const QString &key, const QVariant &input)
{
    const bool known = m_defaults.contains(key);
    if (!known && !key.contains(QLatin1Char('.')))
        return tr("Musica doesn't know “%1”").arg(key);

    QJsonValue json;
    const int type = known ? m_defaults.value(key).metaType().id() : QMetaType::Double;
    if (type == QMetaType::QColor) {
        const QColor c = input.metaType().id() == QMetaType::QColor ? input.value<QColor>()
                                                                     : QColor::fromString(input.toString().trimmed());
        if (!c.isValid())
            return tr("not a colour: write it like #ff8800, or #80ff8800 to make it see-through");
        json = c.name(c.alpha() < 255 ? QColor::HexArgb : QColor::HexRgb);
    } else if (type == QMetaType::QString) {
        json = input.toString();
    } else if (type == QMetaType::Bool) {
        json = input.toBool();
    } else {
        bool ok = false;
        const double number = input.toString().trimmed().toDouble(&ok);
        if (!ok)
            return tr("not a number");
        if (number < 0)
            return tr("can't be below 0");
        json = number;
    }

    const QVariant value = toValue(key, json);
    if (value == baseValues().value(key)) {
        if (m_changes.remove(key))
            touch();
        return {};
    }
    if (m_changes.value(key) != json.toVariant()) {
        m_changes.insert(key, json.toVariant());
        touch();
    }
    return {};
}

void ThemeDocument::reset(const QString &key)
{
    if (m_changes.remove(key))
        touch();
}

QString ThemeDocument::text(const QString &key) const
{
    const QVariant v = values().value(key);
    if (v.metaType().id() == QMetaType::QColor) {
        const QColor c = v.value<QColor>();
        return c.name(c.alpha() < 255 ? QColor::HexArgb : QColor::HexRgb);
    }
    return v.toString();
}

QByteArray ThemeDocument::serialize() const
{
    // Written by hand to keep dark.json's order (QJsonObject sorts keys).
    QByteArray out = "{\n";
    QStringList blocks;
    const auto meta = [&](const char *key, const QString &value) {
        if (!value.isEmpty())
            blocks.append(QStringLiteral("    \"%1\": %2").arg(QLatin1String(key), QString::fromUtf8(jsonText(value))));
    };
    meta("name", m_name);
    meta("author", m_author);
    meta("description", m_description);
    meta("extends", m_base);
    QString head = blocks.join(QStringLiteral(",\n"));

    // Sections in dark.json's order, then sections only this file had, then details.
    QList<std::pair<QString, QStringList>> sections;
    for (const QVariant &s : m_sections) {
        const QVariantMap section = s.toMap();
        if (section.value(QStringLiteral("name")).toString() == kDetails)
            continue; // added last, below
        QStringList keys;
        for (const QString &k : section.value(QStringLiteral("keys")).toStringList())
            if (m_changes.contains(k))
                keys.append(k);
        sections.append({section.value(QStringLiteral("name")).toString(), keys});
    }
    QStringList details;
    for (auto it = m_changes.cbegin(); it != m_changes.cend(); ++it) {
        if (m_sectionOf.contains(it.key()))
            continue;
        const QString extra = m_extraSection.value(it.key());
        if (extra.isEmpty()) {
            details.append(it.key());
            continue;
        }
        auto s = std::find_if(sections.begin(), sections.end(), [&](const auto &p) { return p.first == extra; });
        if (s == sections.end())
            sections.append({extra, {it.key()}});
        else
            s->second.append(it.key());
    }
    sections.append({kDetails, details});

    QStringList sectionTexts;
    for (const auto &[name, keys] : std::as_const(sections)) {
        if (keys.isEmpty())
            continue;
        QStringList lines;
        for (const QString &k : keys)
            lines.append(QStringLiteral("        \"%1\": %2")
                             .arg(k, QString::fromUtf8(jsonText(QJsonValue::fromVariant(m_changes.value(k))))));
        sectionTexts.append(QStringLiteral("    \"%1\": {\n%2\n    }").arg(name, lines.join(QStringLiteral(",\n"))));
    }
    QString body = head;
    if (!sectionTexts.isEmpty())
        body += (body.isEmpty() ? QString() : QStringLiteral(",\n\n")) + sectionTexts.join(QStringLiteral(",\n\n"));
    out += body.toUtf8() + "\n}\n";
    return out;
}

QString ThemeDocument::save()
{
    QString file = m_file;
    if (file.isEmpty()) {
        const QString name = m_name.trimmed();
        static const QRegularExpression bad(QStringLiteral("[/\\\\:*?\"<>|]"));
        if (name.isEmpty())
            return tr("give the theme a name first");
        if (name.contains(bad))
            return tr("names can't contain / \\ : * ? \" < > |");
        QDir().mkpath(m_themes->folder());
        file = m_themes->folder() + QLatin1Char('/') + name + QStringLiteral(".json");
        if (QFileInfo::exists(file) || QFileInfo::exists(m_themes->folder() + QLatin1Char('/') + name))
            return tr("there's already a theme called “%1”").arg(name);
    }
    QSaveFile f(file);
    if (!f.open(QIODevice::WriteOnly) || f.write(serialize()) < 0 || !f.commit())
        return tr("couldn't save %1: %2").arg(file, f.errorString());
    if (file != m_file) {
        m_file = file;
        emit fileChanged();
    }
    setModified(false);
    m_themes->reload(); // the list shows it
    return {};
}
