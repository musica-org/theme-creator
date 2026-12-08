#pragma once

#include <QJsonValue>
#include <QObject>
#include <QTemporaryDir>
#include <QUrl>
#include <QStringList>
#include <QVariantList>
#include <QVariantMap>

class Themes;

/// The theme being edited: the theme it extends (its base), its name, author
/// and description, and the values it changes. Only those changes are saved,
/// so the file stays small and picks up later changes to its base, like
/// Musica's built-in oled theme. The file is an ordinary Musica theme
/// (Musica's docs/themes.md).
class ThemeDocument : public QObject
{
    Q_OBJECT
    /// The theme it extends, as written in "extends" (e.g. "dark", or a user
    /// theme's name).
    Q_PROPERTY(QString base READ base WRITE setBase NOTIFY changed)
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY changed)
    Q_PROPERTY(QString author READ author WRITE setAuthor NOTIFY changed)
    Q_PROPERTY(QString description READ description WRITE setDescription NOTIFY changed)
    /// Where it's saved; "" until the first save.
    Q_PROPERTY(QString file READ file NOTIFY fileChanged)
    /// Changed since it was opened or saved.
    Q_PROPERTY(bool modified READ isModified NOTIFY modifiedChanged)
    /// Every value as Musica would show it: the base's, with the changes on top.
    Q_PROPERTY(QVariantMap values READ values NOTIFY changed)
    /// The keys this theme changes.
    Q_PROPERTY(QStringList changedKeys READ changedKeys NOTIFY changed)
    /// The keys Musica's dark theme defines, by section, in its order:
    /// [{ name: "colors", keys: [...] }, …].
    Q_PROPERTY(QVariantList sections READ sections CONSTANT)
    /// Colours that are hard to tell apart where Musica draws one on the
    /// other: colour key → [{ against, ratio, needed }] (WCAG contrast; 4.5
    /// for text, 3 for icons and bars). Only colours this theme changes are
    /// listed, so a copy of a built-in theme starts with no warnings.
    Q_PROPERTY(QVariantMap contrast READ contrast NOTIFY changed)
    /// The id other themes extend this one by (its file or folder name); ""
    /// until saved.
    Q_PROPERTY(QString id READ id NOTIFY fileChanged)
    /// The theme's own font file's name ("" when it has none), and its family.
    Q_PROPERTY(QString fontFile READ fontFile NOTIFY changed)
    /// Musica's icons, by name; the ones this theme replaces with its own.
    Q_PROPERTY(QStringList iconNames READ iconNames CONSTANT)
    Q_PROPERTY(QStringList ownIcons READ ownIcons NOTIFY changed)
    /// Goes up with every change: for image URLs that must be read again.
    Q_PROPERTY(int revision READ revision NOTIFY changed)

public:
    explicit ThemeDocument(Themes *themes, QObject *parent = nullptr);

    QString base() const { return m_base; }
    void setBase(const QString &base);
    QString name() const { return m_name; }
    void setName(const QString &name);
    QString author() const { return m_author; }
    void setAuthor(const QString &author);
    QString description() const { return m_description; }
    void setDescription(const QString &description);
    QString file() const { return m_file; }
    bool isModified() const { return m_modified; }
    QVariantMap values() const;
    QStringList changedKeys() const { return m_changes.keys(); }
    QVariantList sections() const { return m_sections; }
    QVariantMap contrast() const;
    QString id() const;
    QString fontFile() const;
    QStringList iconNames() const;
    QStringList ownIcons() const;
    int revision() const { return m_revision; }
    /// Where the preview takes icons from: this theme's own, then its base's.
    QStringList iconDirs() const;

    /// Starts a new, unsaved theme extending `baseId` (a theme id from
    /// Themes.themes: "dark", "user/mine", …).
    Q_INVOKABLE void newTheme(const QString &baseId);
    /// Opens a theme to edit. A built-in one can't be overwritten: opening it
    /// starts a new theme extending it. Returns "" or an error.
    Q_INVOKABLE QString open(const QString &themeId);
    /// Changes a value (a colour as text, e.g. "#ff8800"; a number; …). A value
    /// equal to the base's drops the change. Returns "" or why it's not valid.
    Q_INVOKABLE QString setValue(const QString &key, const QVariant &value);
    /// Back to the base's value.
    Q_INVOKABLE void reset(const QString &key);
    /// Writes the theme to its file, or, the first time, to `<name>.json` in
    /// Musica's themes folder. Returns "" or an error.
    Q_INVOKABLE QString save();
    /// The value as it's written in the file, for a text field ("#ff8800", "12").
    Q_INVOKABLE QString text(const QString &key) const;

    /// Gives the theme its own font: `file` (.ttf or .otf) is copied into the
    /// theme's folder when it's saved. Returns "" or an error.
    Q_INVOKABLE QString setFontFile(const QUrl &file);
    Q_INVOKABLE void resetFontFile();
    /// Replaces Musica's icon `name` with `file` (an SVG, drawn as it is).
    /// Returns "" or an error.
    Q_INVOKABLE QString setIcon(const QString &name, const QUrl &file);
    Q_INVOKABLE void resetIcon(const QString &name);

signals:
    void changed();
    void fileChanged();
    void modifiedChanged();

private:
    void setModified(bool modified);
    void touch();
    /// The base's values, with the defaults filled in.
    QVariantMap baseValues() const;
    /// `value` as Musica reads it from JSON for `key` (QColor, double, …), or invalid.
    QVariant toValue(const QString &key, const QJsonValue &value) const;
    QByteArray serialize() const;
    /// Empties the staging folder, or fills it with `folder`'s font and icons.
    void stage(const QString &folder = {});
    QString stagedFont() const;
    /// Copies the staged font and icons into `folder`, removing what's no
    /// longer used. Returns "" or an error.
    QString writeAssets(const QString &folder);

    Themes *m_themes;
    QVariantMap m_defaults;  ///< the dark theme: every key, with its type
    QVariantList m_sections;
    QHash<QString, QString> m_sectionOf; ///< key → its section in dark.json

    QString m_base = QStringLiteral("dark");
    QString m_name, m_author, m_description;
    QString m_file;
    bool m_modified = false;
    QVariantMap m_changes;  ///< key → value as written in the file (QJsonValue's variant)
    /// Sections of the opened file that Musica doesn't know, kept as they were.
    QHash<QString, QString> m_extraSection; ///< key → section, for keys not in dark.json
    /// The theme's own files (font, icons/) as they'll be saved: a copy of
    /// its folder's, with the changes made since.
    QTemporaryDir m_stage;
    int m_revision = 0;
    QString m_savedFont; ///< the font file the saved theme has, to remove when replaced
    mutable QHash<QString, QString> m_fontFamilies; ///< font file → its family
};
