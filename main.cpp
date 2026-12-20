#include <QGuiApplication>
#include <QQmlApplicationEngine>

#include <QQmlContext>
#include "budgetmanager.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    BudgetManager manager;
    QQmlApplicationEngine engine;

    engine.rootContext()->setContextProperty("budget", &manager);


    engine.loadFromModule("BankApp", "Main");

    return app.exec();
}
