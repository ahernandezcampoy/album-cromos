-- 1. Colecciones principales
CREATE TABLE "album-cromos".collections (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  image_url TEXT,
  owner TEXT,
  total_regular INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2. Grupos de cromos con numeración especial (ej. X1..X20)
CREATE TABLE "album-cromos".special_groups (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  collection_id UUID REFERENCES "album-cromos".collections(id) ON DELETE CASCADE,
  prefix TEXT NOT NULL,
  total INTEGER NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. Progreso de cromos conseguidos por colección
CREATE TABLE "album-cromos".progress (
  collection_id UUID PRIMARY KEY REFERENCES "album-cromos".collections(id) ON DELETE CASCADE,
  acquired JSONB DEFAULT '[]'::jsonb, -- Array de strings: ["1", "4", "X2"]
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Seguridad (RLS - Políticas abiertas temporales para uso familiar sin login)
ALTER TABLE "album-cromos".collections ENABLE ROW LEVEL SECURITY;
ALTER TABLE "album-cromos".special_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE "album-cromos".progress ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Acceso total temporal collections" ON "album-cromos".collections FOR ALL USING (true);
CREATE POLICY "Acceso total temporal special_groups" ON "album-cromos".special_groups FOR ALL USING (true);
CREATE POLICY "Acceso total temporal progress" ON "album-cromos".progress FOR ALL USING (true);