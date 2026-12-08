#include "app/Paths.h"
#include "app/Themes.h"
#include "src/ThemeDocument.h"

#include <QDirIterator>
#include <QFont>
#include <QFontDatabase>
#include <QApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQuickView>

namespace {

// The `Themes` singleton of each QML engine: the creator's own look, or the
// preview's (the theme being edited). Theme.qml reads it as Musica.Core's
// Themes, as in Musica.
Themes *themesOf(QQmlEngine *engine, QJSEngine *)
{
    auto *themes = engine->property("musicaThemes").value<Themes *>();
    QJSEngine::setObjectOwnership(themes, QJSEngine::CppOwnership);
    return themes;
}

} // namespace

int main(int argc, char *argv[])
{
    // QApplication, not QGuiApplication: the system's own file dialogs (KDE's,
    // GTK's, Windows', macOS') need widgets; without them Qt Quick falls back
    // to its own, which can't show hidden folders like ~/.local.
    QApplication app(argc, argv);
    // Musica's name, so Paths finds Musica's folders: its themes folder, and
    // its settings for the theme the creator itself is drawn in.
    QGuiApplication::setApplicationName(QStringLiteral("Musica"));
    QGuiApplication::setApplicationDisplayName(QStringLiteral("Musica Theme Creator"));
    QGuiApplication::setApplicationVersion(QStringLiteral(PROJECT_VERSION));
    QGuiApplication::setDesktopFileName(QStringLiteral("musica-theme-creator"));
    QGuiApplication::setWindowIcon(QIcon(QStringLiteral(":/qt/qml/Musica/ui/assets/images/musica.svg")));

    // Musica's font, bundled (SIL OFL 1.1).
    QDirIterator fonts(QStringLiteral(":/qt/qml/Musica/ui/assets/fonts"), {QStringLiteral("*.ttf")});
    while (fonts.hasNext())
        QFontDatabase::addApplicationFont(fonts.next());
    QGuiApplication::setFont(QFont(QStringLiteral("Neutral Sans")));

    // The creator's own look: Musica's theme when it's a built-in one, dark
    // otherwise, so a theme being made (white on white…) can't make the
    // editor unreadable.
    Themes look;
    bool builtIn = false;
    for (const QVariant &t : look.themes())
        if (t.toMap().value(QStringLiteral("id")) == look.current())
            builtIn = t.toMap().value(QStringLiteral("builtIn")).toBool();
    if (!builtIn)
        look.show(look.valuesOf(QStringLiteral("dark")));

    ThemeDocument document(&look);

    // The preview: the theme being edited, in a QML engine of its own, shown
    // inside the editor's window (Main.qml's WindowContainer).
    Themes previewThemes;
    const auto updatePreview = [&] { previewThemes.show(document.values(), document.iconDirs()); };
    updatePreview();
    QObject::connect(&document, &ThemeDocument::changed, &previewThemes, updatePreview);

    qmlRegisterSingletonType<Themes>("Musica.Core", 1, 0, "Themes", themesOf);
    qmlRegisterSingletonInstance("Musica.Creator", 1, 0, "Document", &document); // the editor's engine only

    QQmlEngine previewEngine;
    previewEngine.setProperty("musicaThemes", QVariant::fromValue(&previewThemes));
    previewEngine.addImageProvider(QStringLiteral("icon"), new IconProvider(&previewThemes));
    QQuickView preview(&previewEngine, nullptr);
    preview.setResizeMode(QQuickView::SizeRootObjectToView);
    // Outside the preview's rounded corners: the editor's own background
    // (a native child window can't be see-through everywhere).
    const auto previewBackdrop = [&] { preview.setColor(look.values().value(QStringLiteral("background")).value<QColor>()); };
    previewBackdrop();
    QObject::connect(&look, &Themes::valuesChanged, &preview, previewBackdrop);
    preview.loadFromModule("Musica", "Preview");

    QQmlApplicationEngine engine;
    engine.setProperty("musicaThemes", QVariant::fromValue(&look));
    engine.addImageProvider(QStringLiteral("icon"), new IconProvider(&look)); // engine owns it
    // The edited theme's icons, for the icons page: image://themeicon/<name>?<Document.revision>
    engine.addImageProvider(QStringLiteral("themeicon"), new IconProvider(&previewThemes));
    engine.setInitialProperties({{QStringLiteral("previewWindow"), QVariant::fromValue(static_cast<QQuickWindow *>(&preview))}});
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(EXIT_FAILURE); }, Qt::QueuedConnection);
    engine.loadFromModule("Musica", "Main");
    return app.exec();
}
