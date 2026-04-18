-- ============================================================
-- VAYU WEATHER APP - Supabase Database Schema
-- Run this in your Supabase SQL Editor
-- ============================================================

-- 1. Search History Table
CREATE TABLE IF NOT EXISTS search_history (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  city_name TEXT NOT NULL,
  state TEXT DEFAULT '',
  lat DECIMAL(9, 6) NOT NULL,
  lon DECIMAL(9, 6) NOT NULL,
  weather_condition TEXT DEFAULT '',
  temperature INTEGER DEFAULT 0,
  searched_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index for fast recent searches
CREATE INDEX IF NOT EXISTS idx_search_history_searched_at 
  ON search_history (searched_at DESC);

-- 2. Favorite Cities Table
CREATE TABLE IF NOT EXISTS favorite_cities (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  city_name TEXT NOT NULL,
  state TEXT DEFAULT '',
  lat DECIMAL(9, 6) NOT NULL,
  lon DECIMAL(9, 6) NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(city_name)
);

-- 3. Weather Cache Table (saves API calls)
CREATE TABLE IF NOT EXISTS weather_cache (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  city_key TEXT UNIQUE NOT NULL,   -- "lat_lon" or "cityname"
  weather_data JSONB NOT NULL,
  cached_at TIMESTAMPTZ DEFAULT NOW(),
  expires_at TIMESTAMPTZ NOT NULL
);

-- Index for fast cache lookup
CREATE INDEX IF NOT EXISTS idx_weather_cache_city_key 
  ON weather_cache (city_key);

CREATE INDEX IF NOT EXISTS idx_weather_cache_expires 
  ON weather_cache (expires_at);

-- ============================================================
-- ROW LEVEL SECURITY (RLS) - Enable for production
-- ============================================================

-- Enable RLS
ALTER TABLE search_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorite_cities ENABLE ROW LEVEL SECURITY;
ALTER TABLE weather_cache ENABLE ROW LEVEL SECURITY;

-- Allow anonymous access for MVP (open app, no login required)
-- Search history: anyone can read and insert
CREATE POLICY "Allow anon read search_history"
  ON search_history FOR SELECT
  USING (true);

CREATE POLICY "Allow anon insert search_history"
  ON search_history FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Allow anon delete search_history"
  ON search_history FOR DELETE
  USING (true);

-- Favorite cities: anyone can CRUD
CREATE POLICY "Allow anon all on favorite_cities"
  ON favorite_cities FOR ALL
  USING (true)
  WITH CHECK (true);

-- Weather cache: anyone can read/write
CREATE POLICY "Allow anon all on weather_cache"
  ON weather_cache FOR ALL
  USING (true)
  WITH CHECK (true);

-- ============================================================
-- AUTO-CLEANUP: Delete old cache and history
-- ============================================================

-- Function to clean expired cache
CREATE OR REPLACE FUNCTION clean_expired_weather_cache()
RETURNS void AS $$
BEGIN
  DELETE FROM weather_cache WHERE expires_at < NOW();
END;
$$ LANGUAGE plpgsql;

-- Function to keep only last 50 search history entries
CREATE OR REPLACE FUNCTION trim_search_history()
RETURNS TRIGGER AS $$
BEGIN
  DELETE FROM search_history
  WHERE id NOT IN (
    SELECT id FROM search_history
    ORDER BY searched_at DESC
    LIMIT 50
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trim_search_history_trigger
  AFTER INSERT ON search_history
  FOR EACH ROW
  EXECUTE FUNCTION trim_search_history();

-- ============================================================
-- SAMPLE DATA (Optional - for testing)
-- ============================================================

INSERT INTO search_history (city_name, state, lat, lon, weather_condition, temperature)
VALUES 
  ('Mumbai', 'Maharashtra', 19.0760, 72.8777, 'Clouds', 31),
  ('Pune', 'Maharashtra', 18.5204, 73.8567, 'Clear', 28),
  ('Delhi', 'Delhi', 28.6139, 77.2090, 'Haze', 35)
ON CONFLICT DO NOTHING;
