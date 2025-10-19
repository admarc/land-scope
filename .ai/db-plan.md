# Schemat bazy danych PostgreSQL dla Land Scope (MVP)

## 1. Tabele

### users
- id UUID PRIMARY KEY
- email TEXT UNIQUE NOT NULL
- encrypted_password: VARCHAR NOT NULL
- created_at TIMESTAMPTZ NOT NULL DEFAULT now()
- updated_at TIMESTAMPTZ

### user_preferences
- user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE
- property_size_range numrange            -- zakres preferowanej powierzchni działki
- population_size_range numrange          -- zakres preferowanej wielkości miejscowości
- media_preferences JSONB NOT NULL       -- np. {"water":"yes","electricity":"neutral","gas":"no","sewage":"yes"}
- environment_preferences JSONB NOT NULL -- np. {"forest":"yes","lake":"no","sea":"neutral","mountains":"yes"}
- created_at TIMESTAMPTZ NOT NULL DEFAULT now()
- updated_at TIMESTAMPTZ

### plots
- id SERIAL PRIMARY KEY
- plot_number TEXT NOT NULL
- area_code TEXT NOT NULL
- city TEXT NOT NULL
- address TEXT                      -- opcjonalny
- created_at TIMESTAMPTZ NOT NULL DEFAULT now()
- updated_at TIMESTAMPTZ
- UNIQUE (plot_number, area_code, city)

### analyses
- id SERIAL PRIMARY KEY
- user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE
- plot_id INTEGER NOT NULL REFERENCES plots(id) ON DELETE CASCADE
- main_score INTEGER NOT NULL      -- główna ocena zagregowana
- breakdown JSONB NOT NULL        -- szczegółowy breakdown ocen
- services JSONB NOT NULL         -- lista usług i atrakcji (JSON)
- created_at TIMESTAMPTZ NOT NULL DEFAULT now()
- updated_at TIMESTAMPTZ


## 2. Relacje między tabelami

- users 1:1 user_preferences (users.id = user_preferences.user_id)
- users 1:N analyses (users.id = analyses.user_id)
- plots 1:N analyses (plots.id = analyses.plot_id)


## 3. Indeksy

- BTREE UNIQUE na plots(plot_number, area_code, city)
- BTREE na analyses(user_id, created_at DESC)

enabled by default for foreign keys:
- user_preferences(user_id)
- analyses(user_id)
- analyses(plot_id)


## 4. Row-Level Security (RLS)

Dla tabel: user_preferences, analyses

```sql
-- Włącz RLS
ALTER TABLE user_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE analyses ENABLE ROW LEVEL SECURITY;

-- Polityka: tylko własne rekordy
CREATE POLICY users_only_preferences ON user_preferences
  FOR ALL USING (user_id = current_setting('request.jwt.claim.sub')::UUID);

CREATE POLICY users_only_analyses ON analyses
  FOR ALL USING (user_id = current_setting('request.jwt.claim.sub')::UUID);
```

## 5. Dodatkowe uwagi

- Klucze obce z ON DELETE CASCADE zapewniają czyszczenie zależnych rekordów.
- Brak wersjonowania preferencji (jedna tabela user_preferences).
- Brak partycjonowania i zaawansowanych indeksów (GIN, przestrzennych) w MVP.
- Typy JSONB i numrange zoptymalizowane pod filtrowanie.
- Wszystkie tabele posiadają kolumny created_at i updated_at dla audytu.