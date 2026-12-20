#include "budgetmanager.h"

BudgetManager::BudgetManager(QObject *parent) : QObject(parent)
{
    m_currency = m_db.loadCurrency();
    m_activeEnvelopeId = m_db.loadActiveEnvelopeId();
}


QString BudgetManager::getCurrency() const{
    return m_currency;
}

void BudgetManager::setCurrency(const QString& newCurr){
    if(newCurr.trimmed().isEmpty()|| m_currency== newCurr) return;

    m_currency = newCurr.trimmed();
    m_db.saveCurrency(m_currency);

    emit currencyChanged();
}

void BudgetManager::addEnvelope(const QString& title, int percent){
    if(title.trimmed().isEmpty() || percent <= 0) return;
    int used = m_db.getUsedPercent();
    if(used + percent > 100) return;
    m_db.insertEnvelope(title.trimmed(),percent);
    m_db.updateSystemEnvelopePercent(100 - (used + percent));
    emit envelopesChanged();
}

QVariantList BudgetManager::getEnvelopes(){
    return m_db.fetchEnvelopes();
}

int BudgetManager::getActiveEnvelopeId() const{
    return m_activeEnvelopeId;
}
void BudgetManager::setActiveEnvelopeId(int id){
    if(id<=0||m_activeEnvelopeId == id) return;
    m_activeEnvelopeId = id;
    m_db.saveActiveEnvelopeId(m_activeEnvelopeId);

    emit activeEnvelopeIdChanged();
}

void BudgetManager::addTransaction(const QString& type, const QString& category, double amount, const QString& note){
    if(amount<=0 || category.trimmed().isEmpty()) return;
    QString currDate= QDateTime::currentDateTime().toString("dd.MM.yyyy HH:mm");
    m_db.insertTransaction(type, currDate, category.trimmed(), amount, note.trimmed(), m_activeEnvelopeId);
    double delta = 0;
    if(type == "expense"){
        delta = -amount;
        m_db.updateEnvelopeBalance(m_activeEnvelopeId,delta);
    }
    else {
        QVariantList envelopes = m_db.fetchEnvelopes();
        for (const QVariant& item : envelopes){
            QVariantMap env = item.toMap();
            int id = env["id"].toInt();
            int percent = env["percent"].toInt();
            double share = amount * percent / 100.0;
            if(share > 0) m_db.updateEnvelopeBalance(id, share);
        }
    }

    emit transactionsChanged();
    emit envelopesChanged();
}

QVariantList BudgetManager::getTransactions(const QString& type){
    return m_db.fetchTransactions(type);
}

void BudgetManager::addCategory(const QString& title, const QString& type){
    if (title.trimmed().isEmpty()) return;
    m_db.insertCategory(title.trimmed(), type);
    emit categoriesChanged();
}
QVariantList BudgetManager::getCategories(const QString& type){
    return m_db.fetchCategories(type);
}
void BudgetManager::deleteCategory(int id){
    if(id <= 0) return;
    m_db.archiveCategory(id);
    emit categoriesChanged();
}

void BudgetManager::editEnvelope(int id, const QString& title, int percent) {
    if (id <= 1 || title.trimmed().isEmpty() || percent <= 0) return;
    int otherUsed = m_db.getUsedPercentExcept(id);
    if (otherUsed + percent > 100) return;

    m_db.updateEnvelope(id, title.trimmed(), percent);
    m_db.updateSystemEnvelopePercent(100 - (otherUsed + percent));
    emit envelopesChanged();
}

void BudgetManager::deleteEnvelope(int id) {
    if (id <= 1) return;
    m_db.archiveEnvelope(id);

    if (m_activeEnvelopeId == id) {
        setActiveEnvelopeId(1);
    }

    m_db.updateSystemEnvelopePercent(100 - m_db.getUsedPercent());
    emit envelopesChanged();
}
