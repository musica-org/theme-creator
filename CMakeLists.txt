cmake_minimum_required(VERSION 3.21)

project(MusicaThemeCreator VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick Svg Widgets)
qt_standard_project_setup(REQUIRES 6.5)
qt_policy(SET QTP0004 NEW)

# Musica's sources: the theme engine, the controls, the icons and the built-in
# themes are built from them, never copied. The submodule by default; point
# this at another checkout to try changes to Musica before they're pushed.
set(MUSICA_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/third_party/musica"
    CACHE PATH "Musica's source tree")
if(NOT EXISTS "${MUSICA_SOURCE_DIR}/app/Themes.cpp")
    message(FATAL_ERROR "Musica's sources are missing: run `git submodule update --init`")
endif()
set(M "${MUSICA_SOURCE_DIR}")

qt_add_executable(musica-theme-creator
    src/main.cpp
    src/ThemeDocument.h    src/ThemeDocument.cpp
    # From Musica
    ${M}/app/Themes.h      ${M}/app/Themes.cpp
    ${M}/app/Paths.h       ${M}/app/Paths.cpp
    ${M}/platform/LegacySettings.h ${M}/platform/LegacySettings.cpp
)
target_include_directories(musica-theme-creator PRIVATE "${M}" "${CMAKE_CURRENT_SOURCE_DIR}")

# The QML module is "Musica", like Musica's own, so Musica's QML files and
# Themes find their files at the same paths (":/qt/qml/Musica/ui/...").
# Musica's files keep their paths under ui/; the creator's are under creator/.
set(musica_qml
    ui/Theme.qml
    ui/IconButton.qml
    ui/TabSwitch.qml
    ui/CoverArt.qml
    ui/Dropdown.qml
    ui/OptionRow.qml
    ui/OptionSlider.qml
    ui/OptionCheckBox.qml
    ui/ConfirmPopup.qml
)
set(qml_files)
foreach(file IN LISTS musica_qml)
    set_source_files_properties("${M}/${file}" PROPERTIES QT_RESOURCE_ALIAS "${file}")
    list(APPEND qml_files "${M}/${file}")
endforeach()
set_source_files_properties("${M}/ui/Theme.qml" PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

set(creator_qml
    creator/Main.qml
    creator/PillButton.qml
    creator/ValueRow.qml
    creator/ColourPicker.qml
    creator/ColourRow.qml
    creator/ColoursPage.qml
    creator/Preview.qml
    creator/Checkerboard.qml
    creator/NumberRow.qml
    creator/NumberPage.qml
    creator/FontPage.qml
    creator/IconsPage.qml
    creator/ShapesPage.qml
    creator/SizesPage.qml
    creator/EffectsPage.qml
)
list(APPEND qml_files ${creator_qml})

# Musica's built-in themes, icons, fonts and app icon, at their Musica paths.
file(GLOB musica_resources RELATIVE "${M}"
    "${M}/ui/themes/*.json"
    "${M}/ui/assets/icons/*.svg"
    "${M}/ui/assets/fonts/*.ttf"
    "${M}/ui/assets/images/musica.svg")
set(resources)
foreach(file IN LISTS musica_resources)
    set_source_files_properties("${M}/${file}" PROPERTIES QT_RESOURCE_ALIAS "${file}")
    list(APPEND resources "${M}/${file}")
endforeach()

qt_add_qml_module(musica-theme-creator
    URI Musica
    VERSION 1.0
    QML_FILES ${qml_files}
    RESOURCES ${resources}
)

target_link_libraries(musica-theme-creator PRIVATE Qt6::Quick Qt6::Svg Qt6::Widgets)
target_compile_definitions(musica-theme-creator PRIVATE PROJECT_VERSION="${PROJECT_VERSION}")

set_target_properties(musica-theme-creator PROPERTIES
    WIN32_EXECUTABLE TRUE
    MACOSX_BUNDLE TRUE
)
