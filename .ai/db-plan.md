# Plan Bazy Danych - Apriary Summary

## 1. Lista Tabel

### Typy niestandardowe (ENUM)

Najpierw tworzymy niestandardowy typ `source_enum`, aby zarządzać pochodzeniem podsumowania.

```sql
CREATE TYPE source_enum AS ENUM ('ai_full', 'ai_partial', 'manual');
```

### Tabela: `users`

This table is managed by Supabase's built-in authentication system (`auth.users`), so we do not need to define it here. It contains user information such as `id`, `email`, `password_hash`, etc.

### Tabela: `summaries`

Przechowuje podsumowania prac pasiecznych, zarówno te wygenerowane przez AI, jak i dodane manualnie.

| Nazwa kolumny      | Typ danych                               | Ograniczenia                                                              | Opis                                                                                                |
| ------------------ | ---------------------------------------- | ------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| `id`               | `UUID`                                   | `PRIMARY KEY`, `DEFAULT gen_random_uuid()`                                | Unikalny identyfikator podsumowania.                                                                |
| `user_id`          | `UUID`                                   | `NOT NULL`, `REFERENCES auth.users(id) ON DELETE CASCADE`                 | Identyfikator użytkownika (właściciela) z tabeli `auth.users` w Supabase.                           |
| `generation_id`    | `UUID`                                   | `NULL`, `REFERENCES generations(id) ON DELETE SET NULL`                   | Opcjonalny klucz obcy do tabeli `generations`, wskazujący na proces generowania przez AI.           |
| `date`             | `DATE`                                   | `NULL`                                                                    | Data przeglądu ula.                                                                                 |
| `hive_number`      | `VARCHAR(15)`                            | `NULL`                                                                    | Numer lub identyfikator ula.                                                                        |
| `special_features` | `TEXT`                                   | `NULL`                                                                    | Pole na dodatkowe, szczególne cechy lub notatki.                                                    |
| `observations`     | `TEXT`                                   | `NOT NULL`                                                                | Surowy tekst obserwacji, który jest podstawą do generowania podsumowania.                           |
| `source`           | `source_enum`                            | `NOT NULL`, `DEFAULT 'ai_full'`                                           | Określa pochodzenie podsumowania: `ai_full` (bez edycji), `ai_partial` (po edycji), `manual`.       |
| `created_at`       | `TIMESTAMPTZ`                            | `NOT NULL`, `DEFAULT now()`                                               | Znacznik czasu utworzenia rekordu.                                                                  |
| `updated_at`       | `TIMESTAMPTZ`                            | `NOT NULL`, `DEFAULT now()`                                               | Znacznik czasu ostatniej aktualizacji rekordu (aktualizowany przez trigger).                        |

### Tabela: `generations`

Przechowuje metadane dotyczące procesów generowania podsumowań przez AI. Każdy wiersz reprezentuje jedno zadanie wsadowe (np. z jednego importu CSV).

| Nazwa kolumny               | Typ danych    | Ograniczenia                               | Opis                                                                                             |
| --------------------------- | ------------- | ------------------------------------------ | ------------------------------------------------------------------------------------------------ |
| `id`                        | `UUID`        | `PRIMARY KEY`, `DEFAULT gen_random_uuid()` | Unikalny identyfikator procesu generowania.                                                      |
| `user_id`                   | `UUID`        | `NOT NULL`, `REFERENCES auth.users(id)`    | Identyfikator użytkownika, który zainicjował proces.                                             |
| `model`                     | `TEXT`        | `NOT NULL`                                 | Nazwa modelu AI użytego do generowania.                                                          |
| `generated_count`           | `INTEGER`     | `NOT NULL`, `DEFAULT 0`                    | Liczba podsumowań wygenerowanych w tym procesie.                                                 |
| `accepted_unedited_count`   | `INTEGER`     | `NOT NULL`, `DEFAULT 0`                    | Liczba zaakceptowanych podsumowań bez edycji (`source` = `ai_full`).                             |
| `accepted_edited_count`     | `INTEGER`     | `NOT NULL`, `DEFAULT 0`                    | Liczba zaakceptowanych podsumowań po edycji (`source` = `ai_partial`).                           |
| `source_text_length`        | `TEXT`        | `NULL`                                     | Długość tekstu źródłowego użytego do generowania (np. suma znaków).                              |
| `duration_ms`               | `INTEGER`     | `NOT NULL`                                 | Czas trwania procesu generowania w milisekundach.                                                |
| `created_at`                | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()`                | Znacznik czasu utworzenia rekordu.                                                               |
| `updated_at`                | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()`                | Znacznik czasu ostatniej aktualizacji rekordu (aktualizowany przez trigger).                     |

### Tabela: `generation_error_logs`

Rejestruje błędy, które wystąpiły podczas procesu generowania podsumowań, np. błędy walidacji danych wejściowych lub błędy odpowiedzi z API.

| Nazwa kolumny        | Typ danych    | Ograniczenia                               | Opis                                                              |
| -------------------- | ------------- | ------------------------------------------ | ----------------------------------------------------------------- |
| `id`                 | `UUID`        | `PRIMARY KEY`, `DEFAULT gen_random_uuid()` | Unikalny identyfikator logu błędu.                                |
| `user_id`            | `UUID`        | `NOT NULL`, `REFERENCES auth.users(id)`    | Identyfikator użytkownika, którego dotyczył błąd.                 |
| `model`              | `TEXT`        | `NULL`                                     | Model AI, jeśli błąd wystąpił podczas komunikacji z nim.          |
| `source_text_length` | `TEXT`        | `NULL`                                     | Długość tekstu źródłowego, który spowodował błąd.                |
| `error_code`         | `TEXT`        | `NULL`                                     | Kod błędu (np. z API, walidacji).                                 |
| `error_message`      | `TEXT`        | `NULL`                                     | Szczegółowy opis błędu.                                           |
| `created_at`         | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()`                | Znacznik czasu wystąpienia błędu.                                 |

## 2. Relacje Między Tabelami

- **Użytkownik a Podsumowania (`auth.users` -> `summaries`)**: Relacja **jeden-do-wielu**. Jeden użytkownik może mieć wiele podsumowań.
  - `summaries.user_id` -> `auth.users.id`
- **Użytkownik a Generacje (`auth.users` -> `generations`)**: Relacja **jeden-do-wielu**. Jeden użytkownik może zainicjować wiele procesów generowania.
  - `generations.user_id` -> `auth.users.id`
- **Użytkownik a Logi Błędów (`auth.users` -> `generation_error_logs`)**: Relacja **jeden-do-wielu**.
  - `generation_error_logs.user_id` -> `auth.users.id`
- **Generacja a Podsumowania (`generations` -> `summaries`)**: Relacja **jeden-do-wielu**. Jeden proces generowania może utworzyć wiele podsumowań. Relacja jest opcjonalna (`generation_id` może być `NULL` dla ręcznie tworzonych podsumowań).
  - `summaries.generation_id` -> `generations.id`

## 3. Indeksy

Dla MVP, oprócz indeksów tworzonych automatycznie dla kluczy podstawowych i obcych, dodajemy następujące indeksy w celu optymalizacji najczęstszych zapytań.

- **`summaries`**:
  - `CREATE INDEX ON summaries (user_id, created_at DESC);` - Przyspiesza pobieranie posortowanej listy podsumowań dla konkretnego użytkownika.
- **`generations`**:
  - `CREATE INDEX ON generations (user_id);` - Przyspiesza zapytania filtrujące generacje po użytkowniku.
- **`generation_error_logs`**:
  - `CREATE INDEX ON generation_error_logs (user_id);` - Przyspiesza zapytania filtrujące logi błędów po użytkowniku.

## 4. Zasady PostgreSQL (Row-Level Security)

Zgodnie z wymaganiami, RLS zostanie włączone dla tabeli `summaries`, `generations` i `generation_error_logs`, aby zapewnić, że użytkownicy mają dostęp wyłącznie do swoich danych.


## 5. Dodatkowe Uwagi i Wyjaśnienia

- **Automatyczna aktualizacja `updated_at`**: Aby kolumna `updated_at` była automatycznie aktualizowana przy każdej zmianie rekordu, należy stworzyć prostą funkcję i trigger.
