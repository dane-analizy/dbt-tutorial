# Quick Start w DBT

## 🛠️ Instalacja i Pierwsze Kroki (Quick Start)

Zanim zaczniesz transformować dane, musisz przygotować środowisko na swoim komputerze.

### 1. Instalacja dbt

Zakładając, że masz zainstalowanego Pythona, otwórz terminal i wpisz:

```bash
# Instalacja adapterów dla Twoich baz danych
pip install dbt-duckdb dbt-postgres
```

### 2. Weryfikacja połączenia

Wejdź do folderu projektu w terminalu i sprawdź, czy dbt "widzi" Twoje pliki konfiguracyjne:

```bash
dbt debug
```

*Jeśli zobaczysz `All checks passed`, jesteś gotowy do pracy.*

---

## 🏗️ Pełny Cykl Uruchomienia Projektu

Aby przetworzyć dane od zera do gotowych tabel analitycznych, wykonuj komendy w tej kolejności:

### Krok A: Załadowanie danych surowych (Seeds)

Wgrywamy pliki CSV do bazy danych.

```bash
dbt seed
```

**Co się dzieje:** dbt tworzy tabele w schemacie `main` (DuckDB) na podstawie plików w folderze `data/raw/`.

### Krok B: Instalacja paczek

Pobieramy biblioteki zewnętrzne (np. `dbt_utils`).

```bash
dbt deps
```

### Krok C: Budowanie modeli (Run)

Uruchamiamy transformacje SQL (Staging -> Marts).

```bash
dbt run
```

**Co się dzieje:** dbt wykonuje pliki `.sql` i tworzy widoki/tabele w bazie.

### Krok D: Testowanie (Test)

Sprawdzamy, czy dane są poprawne.

```bash
dbt test
```

**Co się dzieje:** dbt sprawdza unikalność kluczy i poprawność wartości zdefiniowanych w plikach `schema.yml`.

---

## 🔍 Jak sprawdzać postępy?

### 1. Interaktywna Dokumentacja

To najlepszy sposób, aby zobaczyć, co zbudowałeś:

```bash
dbt docs generate
dbt docs serve
```

Otworzy się strona w przeglądarce, gdzie w prawym dolnym rogu znajdziesz **Lineage Graph** – graficzny podgląd przepływu Twoich danych.

### 2. Sprawdzanie konkretnego modelu

Nie musisz zawsze uruchamiać wszystkiego. Możesz wybrać konkretny "kawałek" projektu:

```bash
# Uruchom tylko model stg_customers
dbt run --select stg_customers

# Uruchom model fct_orders i wszystko, co od niego zależy (w górę grafu)
dbt run --select fct_orders+
```

### 3. Praca na Produkcji (Postgres)

Jeśli chcesz powtórzyć cały proces na Postgresie, dodajesz tylko flagę targetu:

```bash
dbt seed --target prod
dbt run --target prod
dbt test --target prod
```


## 🏗️ Struktura Projektu dbt: Logika Warstwowa

W dbt dane płyną z dołu do góry. Każdy folder i plik ma swoje precyzyjne zadanie w tym procesie.

### 1. Konfiguracja Globalna (`root/`)

Zanim dane w ogóle trafią do modeli, dbt musi wiedzieć, jak się połączyć z bazą i jakie biblioteki załadować.

* **`dbt_project.yml`**: Główny mózg projektu. Tu definiujesz nazwę projektu, ścieżki do folderów oraz domyślne ustawienia (np. czy modele mają być tabelami czy widokami).
* **`packages.yml`**: Lista zewnętrznych "wtyczek" (jak `dbt_utils`). Po dodaniu nowej paczki zawsze uruchom `dbt deps`.

---

### 2. Definicja Źródeł (`models/sources.yml`)

To pierwszy punkt styku dbt z Twoją bazą danych. Zamiast wpisywać nazwy tabel na sztywno w kodzie SQL, opisujemy je tutaj.

* **Z czego się składa:**
* `name`: Logiczna nazwa (np. `raw_data`), której używasz w kodzie przez `{{ source() }}`.
* `schema`: Dynamiczna definicja (`main` dla DuckDB, `public` dla Postgres).
* `tables`: Lista surowych tabel (np. `customers`, `orders`).

* **Zadanie:** Pozwala na centralne zarządzanie lokalizacją danych. Jeśli źródło zmieni schemat, zmieniasz jeden plik zamiast dziesięciu modeli.

---

### 3. Warstwa Staging (`models/staging/`)

Pierwsza transformacja. Tutaj "wykuwamy" surowe dane w standard, którego będziemy używać w całym projekcie.

#### 📄 Pliki SQL (np. `stg_orders.sql`)

* **Po co są:** Służą do mapowania 1:1 z tabelami surowymi.
* **Zadania:**
* **Renaming:** Zmiana nazw z systemowych na biznesowe (np. `klient_id` → `customer_id`).
* **Casting:** Upewnienie się, że daty to `DATE`, a kwoty to `NUMERIC`.
* **Basic Cleaning:** Obsługa `NULL`, usuwanie zbędnych spacji.

* **Złota zasada:** Nigdy nie łączymy tutaj wielu tabel (nie robimy `JOIN`).

#### 📄 Plik `schema.yml` (w folderze staging)

* **Po co jest:** To strażnik jakości na wejściu.
* **Zadanie:** Definiuje testy integralności (np. czy `order_id` jest unikalny) oraz dokumentuje techniczne znaczenie kolumn.

---

### 4. Warstwa Marts (`models/marts/`)

To tutaj powstaje wartość biznesowa. Dane ze stagingu są łączone i agregowane w gotowe tabele analityczne.

#### 📄 Pliki SQL (Fakty i Wymiary)

* **Fakty (`fct_orders.sql`):** Przechowują zdarzenia (zamówienia, płatności). Tu liczymy sumy, marże i łączymy transakcje.
* **Wymiary (`dim_customers.sql`):** Przechowują obiekty (klienci, produkty). Tu budujemy "widok 360 stopni", np. łącząc dane klienta z jego historią zakupową.
* **Zadanie:** Odpowiadanie na pytania biznesowe. Używamy tu wyłącznie `{{ ref() }}` do łączenia modeli stagingowych.

#### 📄 Plik `schema.yml` (w folderze marts)

* **Po co jest:** To dokumentacja dla biznesu i analityków.
* **Zadanie:**
* **Opis biznesowy:** Wyjaśnienie, co dokładnie oznacza dana metryka (np. "LTV to suma wszystkich płatności").
* **Testy biznesowe:** Sprawdzanie logiki (np. czy wartość zamówienia nie jest mniejsza niż zero).

---

### 🔄 Podsumowanie Przepływu (Workflow)

1. **Seeds** (CSV) → trafiają do bazy przez `dbt seed`.
2. **Sources** → rejestrują tabele w dbt.
3. **Staging** → czyści i standaryzuje każdą tabelę z osobna.
4. **Marts** → łączy dane w czytelne fakty i wymiary.
5. **Docs** → generuje interaktywny graf i opis danych dla Twojego zespołu.
