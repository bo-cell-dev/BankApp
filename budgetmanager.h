#ifndef BUDGETMANAGER_H
#define BUDGETMANAGER_H

#include <QObject>
#include <QString>
#include <QDateTime>
#include "databasemanager.h"

class BudgetManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString currency READ getCurrency WRITE setCurrency NOTIFY currencyChanged)
    Q_PROPERTY(int activeEnvelopeId READ getActiveEnvelopeId WRITE setActiveEnvelopeId NOTIFY activeEnvelopeIdChanged)
public:
    BudgetManager(QObject *parent = nullptr);
    QString getCurrency() const;
    void setCurrency(const QString& newCurr);

    int getActiveEnvelopeId()const;
    void setActiveEnvelopeId(int id);

    Q_INVOKABLE void addEnvelope(const QString& title, int percent);
    Q_INVOKABLE QVariantList getEnvelopes();

    Q_INVOKABLE void addTransaction(const QString& type, const QString& category, double amount, const QString& note);
    Q_INVOKABLE QVariantList getTransactions(const QString& type = "");

    Q_INVOKABLE void addCategory(const QString& title, const QString& type);
    Q_INVOKABLE QVariantList getCategories(const QString& type);
    Q_INVOKABLE void deleteCategory(int id);

    Q_INVOKABLE void editEnvelope(int id, const QString& title, int percent);
    Q_INVOKABLE void deleteEnvelope(int id);

private:
    QString m_currency = "BYN";
    DatabaseManager m_db;
    int m_activeEnvelopeId = 1;
signals:
    void currencyChanged();
    void activeEnvelopeIdChanged();
    void envelopesChanged();
    void transactionsChanged();
    void categoriesChanged();
};

#endif // BUDGETMANAGER_H
