#include "databasemanager.h"

DatabaseManager::DatabaseManager()
{
    QString dataPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(dataPath);

    QSqlDatabase db = QSqlDatabase::addDatabase("QSQLITE");
    db.setDatabaseName(dataPath + "/bankApp.db");

    if(!db.open())return;
    QSqlQuery sqlquery;
    sqlquery.exec("CREATE TABLE IF NOT EXISTS settings ("
                  "id INTEGER PRIMARY KEY,"
                  "currency TEXT NOT NULL DEFAULT 'BYN',"
                  "active_envelope_id INTEGER NOT NULL DEFAULT 1)"
                  );
    sqlquery.exec("INSERT OR IGNORE INTO settings "
                  "(id, currency, active_envelope_id)"
                  "VALUES (1, 'BYN', 1)");
    sqlquery.exec("CREATE TABLE IF NOT EXISTS envelopes ("
                  "id INTEGER PRIMARY KEY AUTOINCREMENT,"
                  "title TEXT NOT NULL,"
                  "percent INTEGER NOT NULL,"
                  "balance REAL NOT NULL DEFAULT 0.0,"
                  "is_system INTEGER NOT NULL DEFAULT 0,  "
                  "is_archived INTEGER NOT NULL DEFAULT 0"
                  ")");
    sqlquery.exec("INSERT OR IGNORE INTO envelopes (id, title, percent, balance, is_system) "
                  "VALUES (1, 'Нераспределено', 100, 0.0, 1)");
    sqlquery.exec("CREATE TABLE IF NOT EXISTS transactions ("
                  "id INTEGER PRIMARY KEY AUTOINCREMENT,"
                  "type TEXT NOT NULL,      "
                  "date TEXT NOT NULL,      "
                  "category TEXT NOT NULL,   "
                  "amount REAL NOT NULL,    "
                  "note TEXT DEFAULT '',    "
                  "envelope_id INTEGER      "
                  ")");
    sqlquery.exec("CREATE TABLE IF NOT EXISTS categories ("
                  "id INTEGER PRIMARY KEY AUTOINCREMENT,"
                  "title TEXT NOT NULL,"
                  "type TEXT NOT NULL,"
                  "is_system INTEGER NOT NULL DEFAULT 0,"
                  "is_archived INTEGER NOT NULL DEFAULT 0"
                  ")");
    sqlquery.exec("INSERT OR IGNORE INTO categories (id, title, type, is_system) "
                  "VALUES (1, 'Другое', 'expense', 1)");
    sqlquery.exec("INSERT OR IGNORE INTO categories (id, title, type, is_system) "
                  "VALUES (2, 'Другое', 'income', 1)");
}

QString DatabaseManager::loadCurrency(){
    QSqlQuery sqlquery;
    if( sqlquery.exec("SELECT currency FROM settings WHERE id=1")&&sqlquery.next()){
        return sqlquery.value(0).toString();
    }
    return "BYN";
}

void DatabaseManager::saveCurrency(const QString& curr){

    QSqlQuery sqlQuery;
    sqlQuery.prepare("UPDATE settings SET currency = :curr WHERE id = 1");
    sqlQuery.bindValue(":curr", curr);
    sqlQuery.exec();

}

void DatabaseManager::insertEnvelope(const QString& title, int percent){
    QSqlQuery sqlquery;
    sqlquery.prepare("INSERT INTO envelopes (title, percent) VALUES (:title, :percent)");
    sqlquery.bindValue(":title",title);
    sqlquery.bindValue(":percent",percent);
    sqlquery.exec();
}

QVariantList DatabaseManager::fetchEnvelopes(){
    QVariantList qlist;

    QSqlQuery sqlquery;

    if( sqlquery.exec("SELECT id, title, percent, balance, is_system FROM envelopes WHERE is_archived = 0")){
        while(sqlquery.next()){
            QVariantMap qmap;
            qmap["id"] = sqlquery.value(0).toInt();
            qmap["title"] = sqlquery.value(1).toString();
            qmap["percent"] = sqlquery.value(2).toInt();
            qmap["balance"] = sqlquery.value(3).toDouble();
            qmap["is_system"] = sqlquery.value(4).toInt();

            qlist.append(qmap);
        }
    }
    return qlist;
}


int DatabaseManager::loadActiveEnvelopeId() const{
    QSqlQuery sqlquery;

    if (sqlquery.exec("SELECT active_envelope_id FROM settings WHERE id = 1") && sqlquery.next()) {
        return sqlquery.value(0).toInt();
    }
    return 1;
}
void DatabaseManager::saveActiveEnvelopeId(int id){
    QSqlQuery sqlquery;

    sqlquery.prepare("UPDATE settings SET active_envelope_id = :id WHERE id = 1");
    sqlquery.bindValue(":id", id);
    sqlquery.exec();
}

void DatabaseManager::insertTransaction(const QString& type, const QString& date, const QString& category, double amount, const QString& note, int envelopeId){
    QSqlQuery sqlquery;

    sqlquery.prepare("INSERT INTO transactions (type, date, category, amount, note, envelope_id) VALUES (:type, :date, :category, :amount, :note, :envelopeId)");
    sqlquery.bindValue(":type", type);
    sqlquery.bindValue(":date", date);
    sqlquery.bindValue(":category", category);
    sqlquery.bindValue(":amount", amount);
    sqlquery.bindValue(":note", note);
    sqlquery.bindValue(":envelopeId", envelopeId);
    sqlquery.exec();
}

void DatabaseManager::updateEnvelopeBalance(int id, double delta){
    QSqlQuery sqlquery;

    sqlquery.prepare("UPDATE envelopes SET balance = balance + :delta WHERE id = :id");
    sqlquery.bindValue(":id", id);
    sqlquery.bindValue(":delta", delta);
    sqlquery.exec();
}

QVariantList DatabaseManager::fetchTransactions(const QString& type){
    QSqlQuery sqlquery;
    QVariantList qlist;
    if(type.isEmpty()) {
        sqlquery.exec("SELECT id, type, date, category, amount, note, envelope_id FROM transactions ORDER BY id DESC");
    }
    else{
        sqlquery.prepare("SELECT id, type, date, category, amount, note, envelope_id FROM transactions WHERE type = :type ORDER BY id DESC");
        sqlquery.bindValue(":type", type);
        sqlquery.exec();
    }
    while(sqlquery.next()){
        QVariantMap qmap;
        qmap["id"] = sqlquery.value(0).toInt();
        qmap["type"] = sqlquery.value(1).toString();
        qmap["date"] = sqlquery.value(2).toString();
        qmap["category"] = sqlquery.value(3).toString();
        qmap["amount"] = sqlquery.value(4).toDouble();
        qmap["note"] = sqlquery.value(5).toString();
        qmap["envelope_id"] = sqlquery.value(6).toInt();

        qlist.append(qmap);
    }

    return qlist;
}

int DatabaseManager::getUsedPercent(){
    QSqlQuery sqlquery;
    if (sqlquery.exec("SELECT COALESCE(SUM(percent), 0) FROM envelopes WHERE is_system = 0 AND is_archived = 0") && sqlquery.next()) {
        return sqlquery.value(0).toInt();
    }
    return 0;
}
void DatabaseManager::updateSystemEnvelopePercent(int remainingPercent){
    QSqlQuery sqlquery;
    sqlquery.prepare("UPDATE envelopes SET percent = :rem WHERE id = 1");
    sqlquery.bindValue(":rem",remainingPercent);
    sqlquery.exec();
}

QVariantList DatabaseManager::fetchCategories(const QString& type){
    QSqlQuery sqlquery;
    QVariantList qlist;
    sqlquery.prepare("SELECT id, title, is_system FROM categories WHERE type = :type AND is_archived = 0 ORDER BY is_system ASC, id ASC");
    sqlquery.bindValue(":type",type);
    sqlquery.exec();
    while(sqlquery.next()){
        QVariantMap qmap;
        qmap["id"] = sqlquery.value(0).toInt();
        qmap["title"] = sqlquery.value(1).toString();
        qmap["is_system"] = sqlquery.value(2).toInt();

        qlist.append(qmap);
    }

    return qlist;
}

void DatabaseManager::insertCategory(const QString& title, const QString& type){
    QSqlQuery sqlquery;
    sqlquery.prepare("INSERT INTO categories (title, type) VALUES (:title, :type)");
    sqlquery.bindValue(":title",title);
    sqlquery.bindValue(":type",type);
    sqlquery.exec();
}

void DatabaseManager::archiveCategory(int id) {
    QSqlQuery sqlquery;
    sqlquery.prepare("UPDATE categories SET is_archived = 1 WHERE id = :id AND is_system = 0");
    sqlquery.bindValue(":id",id);
    sqlquery.exec();
}

int DatabaseManager::getUsedPercentExcept(int excludeId) {
    QSqlQuery sqlquery;
    sqlquery.prepare("SELECT COALESCE(SUM(percent), 0) FROM envelopes WHERE is_system = 0 AND is_archived = 0 AND id != :id");
    sqlquery.bindValue(":id", excludeId);
    if (sqlquery.exec() && sqlquery.next()) {
        return sqlquery.value(0).toInt();
    }
    return 0;
}

void DatabaseManager::updateEnvelope(int id, const QString& title, int percent) {
    QSqlQuery sqlquery;
    sqlquery.prepare("UPDATE envelopes SET title = :title, percent = :percent WHERE id = :id AND is_system = 0");
    sqlquery.bindValue(":title", title);
    sqlquery.bindValue(":percent", percent);
    sqlquery.bindValue(":id", id);
    sqlquery.exec();
}

void DatabaseManager::archiveEnvelope(int id) {
    QSqlQuery sqlquery;

    sqlquery.prepare("SELECT balance FROM envelopes WHERE id = :id AND is_system = 0");
    sqlquery.bindValue(":id", id);
    double oldBalance = 0.0;
    if (sqlquery.exec() && sqlquery.next()) {
        oldBalance = sqlquery.value(0).toDouble();
    }

    if (oldBalance != 0.0) {
        updateEnvelopeBalance(1, oldBalance);
    }

    sqlquery.prepare("UPDATE envelopes SET is_archived = 1, balance = 0 WHERE id = :id AND is_system = 0");
    sqlquery.bindValue(":id", id);
    sqlquery.exec();
}
