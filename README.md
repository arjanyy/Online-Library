# Online Library

Projekt universitar i përfunduar në grup për lëndën Bazat e të Dhënave.

**Bashkautorë** · [Arjanit Gojani](https://github.com/arjanyy), Armelë Thaçi, Gjergj Çuni, Jeta Krasniqi dhe Ledion Rrahimi.

Modeli lidh librat me autorët dhe zhanret, regjistron anëtarët, huazimet dhe rezervimet. Procedurat lexojnë katalogun dhe historikun e anëtarit. Trigger-at caktojnë afatin e kthimit dhe përditësojnë kopjet e disponueshme.

## Prova në MySQL 8.4

Përdor një instalim testimi që nuk ka bazë me emrin `online_library`. Nga rrënja e projektit hap `mysql -u root -p` dhe ekzekuto skedarët sipas radhës. Nëse krijimi i bazës dështon, ndalo para hapit tjetër.

```sql
SOURCE Skripta.sql
USE online_library;
SOURCE Procedurat.sql
SOURCE Triggers.sql
SOURCE Pyetesoret.sql
SOURCE test.sql
```

Prova krijon një libër, e jep hua, e rezervon dhe e kthen dy ditë me vonesë. Katër vlerat e rezultatit duhet të jenë 1. Në fund transaksioni anulohet me `ROLLBACK`.

Skedarët `library.xml`, `library.dtd` dhe `library.json` ilustrojnë përfaqësime të tjera të të dhënave. Shembujt e kërkimit janë te `XPath_XQuery.txt`.
