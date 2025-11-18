-- 书籍管理系统数据库架构
-- 包含3张主要数据表：books、authors、categories

-- 1. 作者表 (authors)
CREATE TABLE authors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    nationality VARCHAR(100),
    birth_date DATE,
    bio TEXT,
    avatar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. 分类表 (categories)
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    icon VARCHAR(100) DEFAULT 'Document',
    color VARCHAR(7) DEFAULT '#764ba2',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. 图书表 (books)
CREATE TABLE books (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(500) NOT NULL,
    author_id UUID REFERENCES authors(id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    isbn VARCHAR(20) UNIQUE,
    description TEXT,
    cover_url TEXT,
    rating DECIMAL(2,1) CHECK (rating >= 0 AND rating <= 5),
    published_date DATE,
    publisher VARCHAR(255),
    pages INTEGER,
    language VARCHAR(50) DEFAULT 'zh-CN',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引以提高查询性能
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_author_id ON books(author_id);
CREATE INDEX idx_books_category_id ON books(category_id);
CREATE INDEX idx_books_rating ON books(rating);
CREATE INDEX idx_books_created_at ON books(created_at);

CREATE INDEX idx_authors_name ON authors(name);
CREATE INDEX idx_categories_name ON categories(name);

-- 插入示例数据
-- 插入示例作者
INSERT INTO authors (name, nationality, birth_date, bio, avatar_url) VALUES
('金庸', '中国', '1924-03-10', '香港著名武侠小说家，被誉为武侠小说大师', 'https://example.com/jinyong.jpg'),
('J.K.罗琳', '英国', '1965-07-31', '英国著名作家，哈利波特系列作者', 'https://example.com/rowling.jpg'),
('村上春树', '日本', '1949-01-12', '日本当代著名作家', 'https://example.com/murakami.jpg'),
('刘慈欣', '中国', '1963-06-23', '中国科幻作家，三体系列作者', 'https://example.com/liucixin.jpg');

-- 插入示例分类
INSERT INTO categories (name, description, icon, color) VALUES
('文学小说', '各类文学小说作品', 'BookOpen', '#e74c3c'),
('科幻奇幻', '科幻和奇幻类图书', 'ReadingLamp', '#3498db'),
('历史传记', '历史和传记类图书', 'Document', '#f39c12'),
('技术编程', '计算机和编程相关图书', 'DataBoard', '#2ecc71'),
('经管理财', '经济管理和理财类图书', 'Trophy', '#9b59b6'),
('生活艺术', '生活方式和艺术类图书', 'CollectionTag', '#1abc9c');

-- 插入示例图书
INSERT INTO books (title, author_id, category_id, isbn, description, cover_url, rating, published_date, publisher, pages, language) VALUES
('射雕英雄传', 
 (SELECT id FROM authors WHERE name = '金庸'),
 (SELECT id FROM categories WHERE name = '文学小说'),
 '9787108009999',
 '金庸经典武侠小说，讲述了郭靖的成长历程',
 'https://example.com/shediao.jpg',
 4.8,
 '1957-01-01',
 '三联书店',
 1240,
 'zh-CN'),

('哈利波特与魔法石',
 (SELECT id FROM authors WHERE name = 'J.K.罗琳'),
 (SELECT id FROM categories WHERE name = '科幻奇幻'),
 '9787020033430',
 '哈利波特系列第一部，讲述了哈利发现自己是巫师的故事',
 'https://example.com/harry1.jpg',
 4.7,
 '1997-06-26',
 '人民文学出版社',
 309,
 'zh-CN'),

('挪威的森林',
 (SELECT id FROM authors WHERE name = '村上春树'),
 (SELECT id FROM categories WHERE name = '文学小说'),
 '9787544217031',
 '村上春树代表作，描写了大学生渡边的爱情故事',
 'https://example.com/norway.jpg',
 4.2,
 '1987-09-04',
 '上海译文出版社',
 296,
 'zh-CN'),

('三体',
 (SELECT id FROM authors WHERE name = '刘慈欣'),
 (SELECT id FROM categories WHERE name = '科幻奇幻'),
 '9787536692930',
 '刘慈欣科幻小说巨作，讲述了人类与三体文明的接触',
 'https://example.com/threebody.jpg',
 4.9,
 '2008-01-01',
 '重庆出版社',
 302,
 'zh-CN'),

('JavaScript高级程序设计',
 (SELECT id FROM authors WHERE name = 'Nicholas C. Zakas'),
 (SELECT id FROM categories WHERE name = '技术编程'),
 '9787115275790',
 'JavaScript编程经典教程，深入讲解JavaScript语言特性',
 'https://example.com/javascript.jpg',
 4.6,
 '2012-03-01',
 '人民邮电出版社',
 696,
 'zh-CN'),

('人类简史',
 (SELECT id FROM authors WHERE name = '尤瓦尔·赫拉利'),
 (SELECT id FROM categories WHERE name = '历史传记'),
 '9787508647357',
 '从石器时代到21世纪的人类发展史',
 'https://example.com/sapiens.jpg',
 4.4,
 '2014-01-01',
 '中信出版社',
 440,
 'zh-CN');

-- 创建更新时间的触发器函数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 为各表创建更新时间触发器
CREATE TRIGGER update_authors_updated_at BEFORE UPDATE ON authors
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_books_updated_at BEFORE UPDATE ON books
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 设置行级安全策略 (RLS)
ALTER TABLE authors ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE books ENABLE ROW LEVEL SECURITY;

-- 允许所有用户读取数据
CREATE POLICY "Allow all users to read authors" ON authors
    FOR SELECT USING (true);

CREATE POLICY "Allow all users to read categories" ON categories
    FOR SELECT USING (true);

CREATE POLICY "Allow all users to read books" ON books
    FOR SELECT USING (true);

-- 允许所有用户插入、更新、删除数据（为了演示目的，生产环境应该更严格）
CREATE POLICY "Allow all users to modify authors" ON authors
    FOR ALL USING (true);

CREATE POLICY "Allow all users to modify categories" ON categories
    FOR ALL USING (true);

CREATE POLICY "Allow all users to modify books" ON books
    FOR ALL USING (true);

-- 创建视图用于统计信息
CREATE VIEW author_book_stats AS
SELECT 
    a.id,
    a.name,
    COUNT(b.id) as book_count,
    AVG(b.rating) as avg_rating
FROM authors a
LEFT JOIN books b ON a.id = b.author_id
GROUP BY a.id, a.name;

CREATE VIEW category_book_stats AS
SELECT 
    c.id,
    c.name,
    COUNT(b.id) as book_count,
    AVG(b.rating) as avg_rating
FROM categories c
LEFT JOIN books b ON c.id = b.category_id
GROUP BY c.id, c.name;