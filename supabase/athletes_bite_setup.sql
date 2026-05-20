-- ==========================================
-- ATHLETES BITE - SUPABASE DATABASE SCHEMA SETUP
-- ==========================================
-- This SQL script creates the complete database schema for the Athletes Bite application,
-- including table structures, relations, Row Level Security (RLS) policies, triggers,
-- indexes, and default branded seed data (Athletes Bite menu, settings, and GCash payments).
--
-- Recommended: Execute this in the Supabase SQL Editor.
-- ==========================================

-- 1. UTILITY FUNCTIONS & TRIGGER CONFIGURATIONS
-- ------------------------------------------

-- Create updated_at trigger function if not exists
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Create function to check if discount is active based on time bounds
CREATE OR REPLACE FUNCTION is_discount_active(
  discount_active boolean,
  discount_start_date timestamptz,
  discount_end_date timestamptz
)
RETURNS boolean AS $$
BEGIN
  -- If discount is not active, return false
  IF NOT discount_active THEN
    RETURN false;
  END IF;
  
  -- If no dates are set, return the discount_active value
  IF discount_start_date IS NULL AND discount_end_date IS NULL THEN
    RETURN discount_active;
  END IF;
  
  -- Check if current time is within the discount period
  RETURN (
    (discount_start_date IS NULL OR now() >= discount_start_date) AND
    (discount_end_date IS NULL OR now() <= discount_end_date)
  );
END;
$$ LANGUAGE plpgsql;

-- Create function to get effective price (discounted or regular)
CREATE OR REPLACE FUNCTION get_effective_price(
  base_price decimal,
  discount_price decimal,
  discount_active boolean,
  discount_start_date timestamptz,
  discount_end_date timestamptz
)
RETURNS decimal AS $$
BEGIN
  -- If discount is active and within date range, return discount price
  IF is_discount_active(discount_active, discount_start_date, discount_end_date) AND discount_price IS NOT NULL THEN
    RETURN discount_price;
  END IF;
  
  -- Otherwise return base price
  RETURN base_price;
END;
$$ LANGUAGE plpgsql;


-- 2. TABLE STRUCTURES & RELATIONSHIPS
-- ----------------------------------

-- Create categories table
CREATE TABLE IF NOT EXISTS categories (
  id text PRIMARY KEY,
  name text NOT NULL,
  icon text NOT NULL DEFAULT '🥗',
  sort_order integer NOT NULL DEFAULT 0,
  active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create menu_items table (with full discount columns)
CREATE TABLE IF NOT EXISTS menu_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text NOT NULL,
  base_price decimal(10,2) NOT NULL,
  category text REFERENCES categories(id) ON DELETE RESTRICT,
  popular boolean DEFAULT false,
  available boolean DEFAULT true,
  image_url text,
  discount_price decimal(10,2),
  discount_start_date timestamptz,
  discount_end_date timestamptz,
  discount_active boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create variations table (for flavors/sizes)
CREATE TABLE IF NOT EXISTS variations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  menu_item_id uuid REFERENCES menu_items(id) ON DELETE CASCADE,
  name text NOT NULL,
  price decimal(10,2) NOT NULL DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Create add_ons table (for extra toppings/fillings)
CREATE TABLE IF NOT EXISTS add_ons (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  menu_item_id uuid REFERENCES menu_items(id) ON DELETE CASCADE,
  name text NOT NULL,
  price decimal(10,2) NOT NULL DEFAULT 0,
  category text NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Create payment_methods table (GCash billing setup)
CREATE TABLE IF NOT EXISTS payment_methods (
  id text PRIMARY KEY,
  name text NOT NULL,
  account_number text NOT NULL,
  account_name text NOT NULL,
  qr_code_url text NOT NULL,
  active boolean DEFAULT true,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create site_settings table (site variables config)
CREATE TABLE IF NOT EXISTS site_settings (
  id text PRIMARY KEY,
  value text NOT NULL,
  type text NOT NULL DEFAULT 'text',
  description text,
  updated_at timestamptz DEFAULT now()
);


-- 3. INDEXES FOR PERFORMANCE OPTIMIZATION
-- ---------------------------------------
CREATE INDEX IF NOT EXISTS idx_menu_items_category ON menu_items(category);
CREATE INDEX IF NOT EXISTS idx_menu_items_discount_active ON menu_items(discount_active);
CREATE INDEX IF NOT EXISTS idx_menu_items_discount_dates ON menu_items(discount_start_date, discount_end_date);
CREATE INDEX IF NOT EXISTS idx_variations_menu_item ON variations(menu_item_id);
CREATE INDEX IF NOT EXISTS idx_addons_menu_item ON add_ons(menu_item_id);


-- 4. ROW LEVEL SECURITY (RLS) POLICIES
-- ------------------------------------
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE variations ENABLE ROW LEVEL SECURITY;
ALTER TABLE add_ons ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE site_settings ENABLE ROW LEVEL SECURITY;

-- Categories policies
DROP POLICY IF EXISTS "Anyone can read categories" ON categories;
CREATE POLICY "Anyone can read categories" ON categories FOR SELECT TO public USING (active = true);
DROP POLICY IF EXISTS "Authenticated users can manage categories" ON categories;
CREATE POLICY "Authenticated users can manage categories" ON categories FOR ALL TO public USING (true) WITH CHECK (true);

-- Menu items policies
DROP POLICY IF EXISTS "Anyone can read menu items" ON menu_items;
CREATE POLICY "Anyone can read menu items" ON menu_items FOR SELECT TO public USING (available = true);
DROP POLICY IF EXISTS "Authenticated users can manage menu items" ON menu_items;
CREATE POLICY "Authenticated users can manage menu items" ON menu_items FOR ALL TO public USING (true) WITH CHECK (true);

-- Variations policies
DROP POLICY IF EXISTS "Anyone can read variations" ON variations;
CREATE POLICY "Anyone can read variations" ON variations FOR SELECT TO public USING (true);
DROP POLICY IF EXISTS "Authenticated users can manage variations" ON variations;
CREATE POLICY "Authenticated users can manage variations" ON variations FOR ALL TO public USING (true) WITH CHECK (true);

-- Add-ons policies
DROP POLICY IF EXISTS "Anyone can read add-ons" ON add_ons;
CREATE POLICY "Anyone can read add-ons" ON add_ons FOR SELECT TO public USING (true);
DROP POLICY IF EXISTS "Authenticated users can manage add-ons" ON add_ons;
CREATE POLICY "Authenticated users can manage add-ons" ON add_ons FOR ALL TO public USING (true) WITH CHECK (true);

-- Payment methods policies
DROP POLICY IF EXISTS "Anyone can read active payment methods" ON payment_methods;
CREATE POLICY "Anyone can read active payment methods" ON payment_methods FOR SELECT TO public USING (active = true);
DROP POLICY IF EXISTS "Authenticated users can manage payment methods" ON payment_methods;
CREATE POLICY "Authenticated users can manage payment methods" ON payment_methods FOR ALL TO public USING (true) WITH CHECK (true);

-- Site settings policies
DROP POLICY IF EXISTS "Anyone can read site settings" ON site_settings;
CREATE POLICY "Anyone can read site settings" ON site_settings FOR SELECT TO public USING (true);
DROP POLICY IF EXISTS "Authenticated users can manage site settings" ON site_settings;
CREATE POLICY "Authenticated users can manage site settings" ON site_settings FOR ALL TO public USING (true) WITH CHECK (true);


-- 5. STORAGE BUCKET CONFIGURATION (IMAGES)
-- ----------------------------------------
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'menu-images',
  'menu-images',
  true,
  5242880, -- 5MB limit
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
) ON CONFLICT (id) DO NOTHING;

-- Allow public read access to menu images
DROP POLICY IF EXISTS "Public read access for menu images" ON storage.objects;
CREATE POLICY "Public read access for menu images" ON storage.objects FOR SELECT TO public USING (bucket_id = 'menu-images');

-- Allow anon users to upload and manage images (Frontend relies on password auth)
DROP POLICY IF EXISTS "Users can upload menu images" ON storage.objects;
CREATE POLICY "Users can upload menu images" ON storage.objects FOR INSERT TO public WITH CHECK (bucket_id = 'menu-images');
DROP POLICY IF EXISTS "Users can update menu images" ON storage.objects;
CREATE POLICY "Users can update menu images" ON storage.objects FOR UPDATE TO public USING (bucket_id = 'menu-images');
DROP POLICY IF EXISTS "Users can delete menu images" ON storage.objects;
CREATE POLICY "Users can delete menu images" ON storage.objects FOR DELETE TO public USING (bucket_id = 'menu-images');

-- 5. AUTO UPDATE TIMESTAMP TRIGGERS
-- ---------------------------------
DROP TRIGGER IF EXISTS update_categories_updated_at ON categories;
CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
DROP TRIGGER IF EXISTS update_menu_items_updated_at ON menu_items;
CREATE TRIGGER update_menu_items_updated_at BEFORE UPDATE ON menu_items FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
DROP TRIGGER IF EXISTS update_payment_methods_updated_at ON payment_methods;
CREATE TRIGGER update_payment_methods_updated_at BEFORE UPDATE ON payment_methods FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
DROP TRIGGER IF EXISTS update_site_settings_updated_at ON site_settings;
CREATE TRIGGER update_site_settings_updated_at BEFORE UPDATE ON site_settings FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();


-- 6. DEFAULT BRANDED SEED DATA (ATHLETES BITE)
-- -------------------------------------------

-- Insert Categories
INSERT INTO categories (id, name, icon, sort_order, active) VALUES
  ('protein-bowls', 'Protein Bowls', '🥗', 1, true),
  ('energy-smoothies', 'Energy Smoothies', '🥤', 2, true),
  ('healthy-wraps', 'Healthy Wraps', '🌯', 3, true),
  ('power-snacks', 'Power Snacks', '💪', 4, true)
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, icon = EXCLUDED.icon, sort_order = EXCLUDED.sort_order;

-- Insert Menu Items
-- Note: Replace UUIDs or use exact keys if mapped to local assets.
INSERT INTO menu_items (id, name, description, base_price, category, popular, available, image_url) VALUES
  ('a0000000-0000-0000-0000-000000000001', 'Grilled Chicken Quinoa Bowl', 'High-protein bowl with organic quinoa, roasted chicken breast, avocado mash, fresh broccoli, and citrus-herb dressing.', 280.00, 'protein-bowls', true, true, 'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=800'),
  ('a0000000-0000-0000-0000-000000000002', 'Premium Ribeye Macro Plate', 'Seared grass-fed ribeye steak served with sweet potato wedges, sautéed spinach, and scrambled egg whites.', 395.00, 'protein-bowls', true, true, 'https://images.pexels.com/photos/769289/pexels-photo-769289.jpeg?auto=compress&cs=tinysrgb&w=800'),
  ('a0000000-0000-0000-0000-000000000003', 'Whey Banana Peanut Butter Smoothie', 'Premium whey isolate protein, fresh banana, natural peanut butter, organic almond milk, and raw honey.', 190.00, 'energy-smoothies', true, true, 'https://images.pexels.com/photos/376464/pexels-photo-376464.jpeg?auto=compress&cs=tinysrgb&w=800'),
  ('a0000000-0000-0000-0000-000000000004', 'Keto Tuna Avocado Wrap', 'Fresh tuna chunks, ripe avocado slices, low-carb spinach wrap, organic romaine, and olive oil dressing.', 240.00, 'healthy-wraps', false, true, 'https://images.pexels.com/photos/461189/pexels-photo-461189.jpeg?auto=compress&cs=tinysrgb&w=800'),
  ('a0000000-0000-0000-0000-000000000005', 'High-Protein Almond Energy Bites', 'Raw organic oats, clean whey protein, sugar-free dark chocolate chips, organic chia seeds, and raw honey.', 120.00, 'power-snacks', false, true, 'https://images.pexels.com/photos/376464/pexels-photo-376464.jpeg?auto=compress&cs=tinysrgb&w=800')
ON CONFLICT (id) DO NOTHING;

-- Insert Variations
INSERT INTO variations (menu_item_id, name, price) VALUES
  ('a0000000-0000-0000-0000-000000000001', 'Double Protein (Extra Chicken Breast)', 80.00),
  ('a0000000-0000-0000-0000-000000000003', 'Plant-Based Vegan Pea Protein Opt', 30.00)
ON CONFLICT DO NOTHING;

-- Insert Add-Ons
INSERT INTO add_ons (menu_item_id, name, price, category) VALUES
  ('a0000000-0000-0000-0000-000000000001', 'Extra Avocado Mash', 40.00, 'extras'),
  ('a0000000-0000-0000-0000-000000000001', 'Soft-boiled Organic Egg', 25.00, 'extras'),
  ('a0000000-0000-0000-0000-000000000003', 'Extra Scoop Premium Whey Isolate', 60.00, 'extras')
ON CONFLICT DO NOTHING;

-- Insert Default Branded Payment Methods
INSERT INTO payment_methods (id, name, account_number, account_name, qr_code_url, sort_order, active) VALUES
  ('gcash', 'GCash', '0905 293 1408', 'Athletes Bite', '/images/payment-qr/gcash-qr-code.jpg', 1, true)
ON CONFLICT (id) DO UPDATE SET account_number = EXCLUDED.account_number, account_name = EXCLUDED.account_name, qr_code_url = EXCLUDED.qr_code_url;

-- Insert Branded Site Settings
INSERT INTO site_settings (id, value, type, description) VALUES
  ('site_name', 'Athletes Bite', 'text', 'The branding name of the healthy active kitchen'),
  ('site_logo', '/logo.jpg', 'image', 'The official brand logo URL for header navigation and menus'),
  ('site_description', 'Athletes Bite - High-protein, nutrient-rich active fitness nutrition that fuels performance!', 'text', 'Branded short description description of the shop'),
  ('currency', '₱', 'text', 'Local currency prefix character for checkout invoice lists'),
  ('currency_code', 'PHP', 'text', 'Standard local payment currency code')
ON CONFLICT (id) DO UPDATE SET value = EXCLUDED.value, description = EXCLUDED.description;
