#ifndef DATABASEMANAGER_H
#define DATABASEMANAGER_H

#include <QObject>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QString>
#include <QVariantList>
#include <QStandardPaths>
#include <QDir>


class DatabaseManager
{

public:
    explicit DatabaseManager();
    QString loadCurrency();
    void saveCurrency(const QString& curr);
    void insertEnvelope(const QString& title, int percent);

    int loadActiveEnvelopeId() const;
    void saveActiveEnvelopeId(int id);

    QVariantList fetchEnvelopes();

    void insertTransaction(const QString& type, const QString& date, const QString& category, double amount, const QString& note, int envelopeId);
    void updateEnvelopeBalance(int id, double delta);

    QVariantList fetchTransactions(const QString& type = "");

    int getUsedPercent();
    void updateSystemEnvelopePercent(int remainingPercent);

    void archiveCategory(int id);
    QVariantList fetchCategories(const QString& type);
    void insertCategory(const QString& title, const QString& type);

    int getUsedPercentExcept(int excludeId);
    void updateEnvelope(int id, const QString& title, int percent);
    void archiveEnvelope(int id);

};

#endif // DATABASEMANAGER_H
