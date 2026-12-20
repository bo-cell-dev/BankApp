cmake_minimum_required(VERSION 3.16)

project(BankApp VERSION 0.1 LANGUAGES CXX)

set(QT_ANDROID_SDK_BUILD_TOOLS_REVISION "35.0.1" CACHE STRING "" FORCE)
set(ANDROID_TARGET_SDK_VERSION "35" CACHE STRING "" FORCE)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick Sql)
find_package(Qt6 REQUIRED COMPONENTS Core)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appBankApp
    main.cpp
)

qt_add_qml_module(appBankApp
    URI BankApp
    VERSION 1.0
    QML_FILES
        Main.qml
        QML_FILES SettingsPage.qml
        QML_FILES IncomePage.qml
        QML_FILES ExpensePage.qml
        SOURCES budgetmanager.h budgetmanager.cpp
        SOURCES databasemanager.h databasemanager.cpp
        RESOURCES android/AndroidManifest.xml android/build.gradle android/res/values/libs.xml android/res/xml/qtprovider_paths.xml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appBankApp PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appBankApp
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
    QT_ANDROID_TARGET_SDK_VERSION 35
    QT_ANDROID_MIN_SDK_VERSION 28
    QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/android"


)

target_link_libraries(appBankApp
    PRIVATE Qt6::Quick Qt6::Sql
)
target_link_libraries(appBankApp PRIVATE Qt6::Core)

include(GNUInstallDirs)
install(TARGETS appBankApp
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
