-- Migration: Create Land Scope MVP Database Schema
-- Purpose: Initialize all core tables for the Land Scope application
-- Affected tables: user_preferences, plots, analyses
-- Special considerations: Enables RLS on user-specific tables, uses JSONB for flexible data storage

-- create extension for uuid generation if not exists
create extension if not exists "uuid-ossp";

-- ============================================================================
-- 1. USERS TABLE
-- ============================================================================
-- core user authentication table managed by supabase auth
-- note: this extends the default auth.users table with additional fields if needed
-- for now, we'll rely on supabase's built-in auth.users table

-- ============================================================================
-- 2. USER_PREFERENCES TABLE
-- ============================================================================
-- stores user preferences for property search criteria
create table user_preferences (
    user_id uuid primary key references auth.users(id) on delete cascade,
    property_size_range numrange,           -- preferred property size range in square meters
    population_size_range numrange,         -- preferred city/town population size range
    media_preferences jsonb not null,       -- utilities preferences: {"water":"yes","electricity":"neutral","gas":"no","sewage":"yes"}
    environment_preferences jsonb not null, -- environment preferences: {"forest":"yes","lake":"no","sea":"neutral","mountains":"yes"}
    created_at timestamptz not null default now(),
    updated_at timestamptz
);

-- enable row level security for user_preferences
alter table user_preferences enable row level security;

-- ============================================================================
-- 3. PLOTS TABLE
-- ============================================================================
-- stores information about land plots/properties
create table plots (
    id serial primary key,
    plot_number text not null,              -- official plot number from cadastral records
    area_code text not null,                -- administrative area code
    city text not null,                     -- city or municipality name
    address text,                           -- optional street address
    created_at timestamptz not null default now(),
    updated_at timestamptz,
    
    -- ensure unique combination of plot identifiers
    unique (plot_number, area_code, city)
);

-- enable row level security for plots (public read access)
alter table plots enable row level security;

-- ============================================================================
-- 4. ANALYSES TABLE
-- ============================================================================
-- stores analysis results for specific plots requested by users
-- all analyses are automatically available to users without need to save them
create table analyses (
    id serial primary key,
    user_id uuid not null references auth.users(id) on delete cascade,
    plot_id integer not null references plots(id) on delete cascade,
    main_score integer not null,            -- aggregated main score (0-100)
    breakdown jsonb not null,               -- detailed score breakdown by category
    services jsonb not null,                -- list of nearby services and attractions
    created_at timestamptz not null default now(),
    updated_at timestamptz
);

-- enable row level security for analyses
alter table analyses enable row level security;

-- ============================================================================
-- 5. INDEXES
-- ============================================================================
-- create performance indexes for common query patterns

-- index for analyses by user and creation date (for user's analysis history)
create index idx_analyses_user_created on analyses(user_id, created_at desc);

-- note: unique index on plots(plot_number, area_code, city) is automatically created by unique constraint
-- note: foreign key indexes on user_id and plot_id are automatically created by postgresql

-- ============================================================================
-- 6. ROW LEVEL SECURITY POLICIES
-- ============================================================================

-- user_preferences policies: users can only access their own preferences
create policy "users can select own preferences" on user_preferences
    for select using (user_id = auth.uid());

create policy "users can insert own preferences" on user_preferences
    for insert with check (user_id = auth.uid());

create policy "users can update own preferences" on user_preferences
    for update using (user_id = auth.uid());

create policy "users can delete own preferences" on user_preferences
    for delete using (user_id = auth.uid());

-- plots policies: public read access for all authenticated users
create policy "authenticated users can select plots" on plots
    for select using (auth.role() = 'authenticated');

-- anon users can also read plots for public search functionality
create policy "anonymous users can select plots" on plots
    for select using (auth.role() = 'anon');

-- analyses policies: users can only access their own analyses
create policy "users can select own analyses" on analyses
    for select using (user_id = auth.uid());

create policy "users can insert own analyses" on analyses
    for insert with check (user_id = auth.uid());

create policy "users can update own analyses" on analyses
    for update using (user_id = auth.uid());

create policy "users can delete own analyses" on analyses
    for delete using (user_id = auth.uid());

-- ============================================================================
-- 7. TRIGGERS FOR UPDATED_AT TIMESTAMPS
-- ============================================================================

-- function to automatically update updated_at timestamp
create or replace function update_updated_at_column()
returns trigger as $$
begin
    new.updated_at = now();
    return new;
end;
$$ language plpgsql;

-- apply updated_at triggers to all tables with updated_at column
create trigger update_user_preferences_updated_at
    before update on user_preferences
    for each row execute function update_updated_at_column();

create trigger update_plots_updated_at
    before update on plots
    for each row execute function update_updated_at_column();

create trigger update_analyses_updated_at
    before update on analyses
    for each row execute function update_updated_at_column();

