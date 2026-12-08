#include "app/Paths.h"
#include "app/Themes.h"
#include "src/ThemeDocument.h"

#include <QDirIterator>
#include <QFont>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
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

    // The creator is drawn in the theme Musica uses; the theme being edited
    // is ThemeDocument's.
    Themes themes;
    qmlRegisterSingletonInstance("Musica.Core", 1, 0, "Themes", &themes);
    ThemeDocument document(&themes);
    qmlRegisterSingletonInstance("Musica.Creator", 1, 0, "Document", &document);

    QQmlApplicationEngine engine;
    engine.addImageProvider(QStringLiteral("icon"), new IconProvider(&themes)); // engine owns it
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(EXIT_FAILURE); }, Qt::QueuedConnection);
    engine.loadFromModule("Musica", "Main");
    return app.exec();
}
