USE logoguard;

INSERT IGNORE INTO brands (name) VALUES
  ('Nike'), ('Adidas'), ('Puma'), ('Jansport'), ('New Balance'), ('Converse'), ('Vans');

INSERT IGNORE INTO categories (name) VALUES
  ('Shoes'), ('T-shirts'), ('Bags'), ('Hoodies'), ('Caps'), ('Sandals'), ('Jackets');

-- Sample products/prices (PHP, illustrative; verify before production use)
INSERT IGNORE INTO products (brand_id, category_id, model_name)
SELECT b.id, c.id, p.model_name
FROM (
  SELECT 'Nike' brand,'Shoes' cat,'Air Force 1' model_name
  UNION ALL SELECT 'Nike','Shoes','Dunk Low'
  UNION ALL SELECT 'Nike','Shoes','Air Max 90'
  UNION ALL SELECT 'Nike','Shoes','Revolution 6'
  UNION ALL SELECT 'Nike','T-shirts','Sportswear Tee'
  UNION ALL SELECT 'Nike','Bags','Backpack'
  UNION ALL SELECT 'Nike','Hoodies','Club Fleece Hoodie'
  UNION ALL SELECT 'Nike','Caps','Heritage86 Cap'
  UNION ALL SELECT 'Nike','Sandals','Benassi Slide'
  UNION ALL SELECT 'Nike','Jackets','Windrunner Jacket'
  UNION ALL SELECT 'Adidas','Shoes','Superstar'
  UNION ALL SELECT 'Adidas','Shoes','Stan Smith'
  UNION ALL SELECT 'Adidas','Shoes','Ultraboost'
  UNION ALL SELECT 'Adidas','Shoes','Grand Court'
  UNION ALL SELECT 'Adidas','T-shirts','Essentials Tee'
  UNION ALL SELECT 'Adidas','Bags','Classic Backpack'
  UNION ALL SELECT 'Adidas','Hoodies','Essentials Hoodie'
  UNION ALL SELECT 'Adidas','Caps','Baseball Cap'
  UNION ALL SELECT 'Adidas','Sandals','Adilette Slide'
  UNION ALL SELECT 'Adidas','Jackets','Tiro Track Jacket'
  UNION ALL SELECT 'Puma','Shoes','Suede Classic'
  UNION ALL SELECT 'Puma','Shoes','Smash'
  UNION ALL SELECT 'Puma','Shoes','RS-X'
  UNION ALL SELECT 'Puma','T-shirts','Logo Tee'
  UNION ALL SELECT 'Puma','Bags','Phase Backpack'
  UNION ALL SELECT 'Puma','Hoodies','Essentials Hoodie'
  UNION ALL SELECT 'Puma','Caps','Running Cap'
  UNION ALL SELECT 'Puma','Sandals','Leadcat Slide'
  UNION ALL SELECT 'Puma','Jackets','Evostripe Jacket'
  UNION ALL SELECT 'Jansport','Bags','SuperBreak Backpack'
  UNION ALL SELECT 'Jansport','Bags','Cross Town Backpack'
  UNION ALL SELECT 'Jansport','Bags','Right Pack'
  UNION ALL SELECT 'New Balance','Shoes','574'
  UNION ALL SELECT 'New Balance','Shoes','550'
  UNION ALL SELECT 'New Balance','Shoes','327'
  UNION ALL SELECT 'New Balance','T-shirts','Sport Essentials Tee'
  UNION ALL SELECT 'New Balance','Hoodies','Sport Essentials Hoodie'
  UNION ALL SELECT 'Converse','Shoes','Chuck Taylor All Star'
  UNION ALL SELECT 'Converse','Shoes','Chuck 70'
  UNION ALL SELECT 'Converse','Shoes','Run Star Hike'
  UNION ALL SELECT 'Converse','T-shirts','Chuck Taylor Tee'
  UNION ALL SELECT 'Vans','Shoes','Old Skool'
  UNION ALL SELECT 'Vans','Shoes','Knu Skool'
  UNION ALL SELECT 'Vans','Shoes','Slip-On'
  UNION ALL SELECT 'Vans','T-shirts','Classic Logo Tee'
  UNION ALL SELECT 'Vans','Bags','Old Skool Backpack'
) p
JOIN brands b ON b.name = p.brand
JOIN categories c ON c.name = p.cat;

INSERT INTO product_prices (product_id, min_price, max_price, currency, condition_label, source)
SELECT pr.id, x.min_price, x.max_price, 'PHP', 'new', 'illustrative seed'
FROM (
  SELECT 'Nike' brand,'Shoes' cat,'Air Force 1' model_name, 4500 min_price, 6000 max_price
  UNION ALL SELECT 'Nike','Shoes','Dunk Low',4500,6000
  UNION ALL SELECT 'Nike','Shoes','Air Max 90',5500,7500
  UNION ALL SELECT 'Nike','Shoes','Revolution 6',2500,3500
  UNION ALL SELECT 'Nike','T-shirts','Sportswear Tee',1000,2000
  UNION ALL SELECT 'Nike','Bags','Backpack',1500,3500
  UNION ALL SELECT 'Nike','Hoodies','Club Fleece Hoodie',2500,4000
  UNION ALL SELECT 'Nike','Caps','Heritage86 Cap',1000,1800
  UNION ALL SELECT 'Nike','Sandals','Benassi Slide',1200,2200
  UNION ALL SELECT 'Nike','Jackets','Windrunner Jacket',3500,5500
  UNION ALL SELECT 'Adidas','Shoes','Superstar',3500,5500
  UNION ALL SELECT 'Adidas','Shoes','Stan Smith',4000,6000
  UNION ALL SELECT 'Adidas','Shoes','Ultraboost',7000,10000
  UNION ALL SELECT 'Adidas','Shoes','Grand Court',2500,4000
  UNION ALL SELECT 'Adidas','T-shirts','Essentials Tee',800,1800
  UNION ALL SELECT 'Adidas','Bags','Classic Backpack',1200,3000
  UNION ALL SELECT 'Adidas','Hoodies','Essentials Hoodie',2000,3500
  UNION ALL SELECT 'Adidas','Caps','Baseball Cap',800,1600
  UNION ALL SELECT 'Adidas','Sandals','Adilette Slide',1200,2200
  UNION ALL SELECT 'Adidas','Jackets','Tiro Track Jacket',2500,4500
  UNION ALL SELECT 'Puma','Shoes','Suede Classic',2500,4500
  UNION ALL SELECT 'Puma','Shoes','Smash',2000,3500
  UNION ALL SELECT 'Puma','Shoes','RS-X',4000,6500
  UNION ALL SELECT 'Puma','T-shirts','Logo Tee',700,1500
  UNION ALL SELECT 'Puma','Bags','Phase Backpack',1000,2500
  UNION ALL SELECT 'Puma','Hoodies','Essentials Hoodie',1800,3200
  UNION ALL SELECT 'Puma','Caps','Running Cap',700,1400
  UNION ALL SELECT 'Puma','Sandals','Leadcat Slide',1000,2000
  UNION ALL SELECT 'Puma','Jackets','Evostripe Jacket',2500,4000
  UNION ALL SELECT 'Jansport','Bags','SuperBreak Backpack',1500,2500
  UNION ALL SELECT 'Jansport','Bags','Cross Town Backpack',2000,4000
  UNION ALL SELECT 'Jansport','Bags','Right Pack',3000,5000
  UNION ALL SELECT 'New Balance','Shoes','574',4500,6500
  UNION ALL SELECT 'New Balance','Shoes','550',5000,7000
  UNION ALL SELECT 'New Balance','Shoes','327',4000,6000
  UNION ALL SELECT 'New Balance','T-shirts','Sport Essentials Tee',1000,1800
  UNION ALL SELECT 'New Balance','Hoodies','Sport Essentials Hoodie',2200,3800
  UNION ALL SELECT 'Converse','Shoes','Chuck Taylor All Star',3000,4500
  UNION ALL SELECT 'Converse','Shoes','Chuck 70',4500,6500
  UNION ALL SELECT 'Converse','Shoes','Run Star Hike',5000,7500
  UNION ALL SELECT 'Converse','T-shirts','Chuck Taylor Tee',900,1600
  UNION ALL SELECT 'Vans','Shoes','Old Skool',3000,4500
  UNION ALL SELECT 'Vans','Shoes','Knu Skool',3500,5000
  UNION ALL SELECT 'Vans','Shoes','Slip-On',2500,4000
  UNION ALL SELECT 'Vans','T-shirts','Classic Logo Tee',900,1600
  UNION ALL SELECT 'Vans','Bags','Old Skool Backpack',1800,3200
) x
JOIN brands b ON b.name=x.brand
JOIN categories c ON c.name=x.cat
JOIN products pr ON pr.brand_id=b.id AND pr.category_id=c.id AND pr.model_name=x.model_name
LEFT JOIN product_prices pp ON pp.product_id=pr.id AND pp.source='illustrative seed'
WHERE pp.id IS NULL;
