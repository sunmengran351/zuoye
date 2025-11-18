-- 修复书籍管理系统数据库架构
-- 移除有问题的中文全文搜索索引，使用标准索引

-- 1. 作者表 (authors)
CREATE TABLE IF NOT EXISTS authors (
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
CREATE TABLE IF NOT EXISTS categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    icon VARCHAR(100) DEFAULT 'Document',
    color VARCHAR(7) DEFAULT '#764ba2',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. 图书表 (books)
CREATE TABLE IF NOT EXISTS books (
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

-- 创建标准索引（兼容所有 PostgreSQL 版本）
CREATE INDEX IF NOT EXISTS idx_books_title ON books(title);
CREATE INDEX IF NOT EXISTS idx_books_author_id ON books(author_id);
CREATE INDEX IF NOT EXISTS idx_books_category_id ON books(category_id);
CREATE INDEX IF NOT EXISTS idx_books_rating ON books(rating);
CREATE INDEX IF NOT EXISTS idx_books_created_at ON books(created_at);

CREATE INDEX IF NOT EXISTS idx_authors_name ON authors(name);
CREATE INDEX IF NOT EXISTS idx_categories_name ON categories(name);

-- 插入示例数据（如果表为空）
INSERT INTO authors (name, nationality, birth_date, bio) VALUES
('金庸', '中国', '1924-03-10', '香港著名武侠小说家，被誉为武侠小说大师'),
('J.K.罗琳', '英国', '1965-07-31', '英国著名作家，哈利波特系列作者'),
('村上春树', '日本', '1949-01-12', '日本当代著名作家'),
('刘慈欣', '中国', '1963-06-23', '中国科幻作家，三体系列作者')
ON CONFLICT DO NOTHING;

INSERT INTO categories (name, description, icon, color) VALUES
('文学小说', '各类文学小说作品', 'BookOpen', '#e74c3c'),
('科幻奇幻', '科幻和奇幻类图书', 'ReadingLamp', '#3498db'),
('历史传记', '历史和传记类图书', 'Document', '#f39c12'),
('技术编程', '计算机和编程相关图书', 'DataBoard', '#2ecc71'),
('经管理财', '经济管理和理财类图书', 'Trophy', '#9b59b6'),
('生活艺术', '生活方式和艺术类图书', 'CollectionTag', '#1abc9c')
ON CONFLICT DO NOTHING;

-- 创建更新时间的触发器函数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 为各表创建更新时间触发器
DROP TRIGGER IF EXISTS update_authors_updated_at ON authors;
CREATE TRIGGER update_authors_updated_at BEFORE UPDATE ON authors
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_categories_updated_at ON categories;
CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_books_updated_at ON books;
CREATE TRIGGER update_books_updated_at BEFORE UPDATE ON books
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 设置行级安全策略 (RLS)
ALTER TABLE authors ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE books ENABLE ROW LEVEL SECURITY;

-- 删除现有策略（如果存在）
DROP POLICY IF EXISTS "Allow all users to read authors" ON authors;
DROP POLICY IF EXISTS "Allow all users to read categories" ON categories;
DROP POLICY IF EXISTS "Allow all users to read books" ON books;
DROP POLICY IF EXISTS "Allow all users to modify authors" ON authors;
DROP POLICY IF EXISTS "Allow all users to modify categories" ON categories;
DROP POLICY IF EXISTS "Allow all users to modify books" ON books;

-- 创建新策略
CREATE POLICY "Allow all users to read authors" ON authors
    FOR SELECT USING (true);

CREATE POLICY "Allow all users to read categories" ON categories
    FOR SELECT USING (true);

CREATE POLICY "Allow all users to read books" ON books
    FOR SELECT USING (true);

CREATE POLICY "Allow all users to modify authors" ON authors
    FOR ALL USING (true);

CREATE POLICY "Allow all users to modify categories" ON categories
    FOR ALL USING (true);

CREATE POLICY "Allow all users to modify books" ON books
    FOR ALL USING (true);