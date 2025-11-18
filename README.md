# 书籍管理系统

一个基于 Supabase 和 Vue.js 的现代化图书管理平台，支持图书信息管理、作者管理、分类管理等功能。

## 🚀 技术栈

- **前端框架**: Vue.js 3 + Vite
- **UI 组件库**: Element Plus
- **数据库**: Supabase (PostgreSQL)
- **部署平台**: Netlify
- **构建工具**: Vite
- **状态管理**: Vue Composition API

## 📋 功能特性

### 🏠 首页
- 统计数据展示（图书总数、作者数量、分类数量）
- 最新图书展示
- 热门作者推荐

### 📚 图书管理
- 图书列表浏览
- 图书搜索和筛选
- 图书添加、编辑、删除
- 评分系统
- 分类管理
- 详细描述

### ✍️ 作者管理
- 作者信息管理
- 作者作品统计
- 作者简介编辑
- 头像管理

### 🏷️ 分类管理
- 图书分类管理
- 分类图标和颜色自定义
- 分类图书统计
- 分类描述

## 🛠️ 数据库设计

### 3张主要数据表

#### 1. authors (作者表)
```sql
- id: UUID (主键)
- name: VARCHAR(255) - 作者姓名
- nationality: VARCHAR(100) - 国籍
- birth_date: DATE - 出生日期
- bio: TEXT - 作者简介
- avatar_url: TEXT - 头像URL
- created_at: TIMESTAMP
- updated_at: TIMESTAMP
```

#### 2. categories (分类表)
```sql
- id: UUID (主键)
- name: VARCHAR(255) - 分类名称
- description: TEXT - 分类描述
- icon: VARCHAR(100) - 图标名称
- color: VARCHAR(7) - 主题色
- created_at: TIMESTAMP
- updated_at: TIMESTAMP
```

#### 3. books (图书表)
```sql
- id: UUID (主键)
- title: VARCHAR(500) - 书名
- author_id: UUID - 作者ID (外键)
- category_id: UUID - 分类ID (外键)
- isbn: VARCHAR(20) - ISBN编号
- description: TEXT - 图书描述
- cover_url: TEXT - 封面图片URL
- rating: DECIMAL(2,1) - 评分 (0-5)
- published_date: DATE - 出版日期
- publisher: VARCHAR(255) - 出版社
- pages: INTEGER - 页数
- language: VARCHAR(50) - 语言
- created_at: TIMESTAMP
- updated_at: TIMESTAMP
```

## 🚀 快速开始

### 1. 克隆项目
```bash
git clone <your-repo-url>
cd book-management-system
```

### 2. 安装依赖
```bash
npm install
```

### 3. 配置 Supabase

#### 3.1 创建 Supabase 项目
1. 访问 [Supabase](https://supabase.com)
2. 创建新项目
3. 在项目设置中获取 URL 和 anon key

#### 3.2 创建数据库表
在 Supabase SQL 编辑器中执行 `supabase-schema.sql` 文件中的SQL语句，或者：
```bash
# 复制SQL内容到 Supabase 控制台的 SQL 编辑器执行
```

#### 3.3 配置环境变量
```bash
# 复制环境变量模板
cp .env.example .env

# 编辑 .env 文件，填入你的 Supabase 配置
VITE_SUPABASE_URL=你的_supabase项目_url
VITE_SUPABASE_ANON_KEY=你的_supabase_anon_key
```

### 4. 启动开发服务器
```bash
npm run dev
```

访问 http://localhost:3000 查看应用

## 📦 构建部署

### 本地构建
```bash
npm run build
```

### 部署到 Netlify

#### 方法一：通过 Git 连接（推荐）
1. 将代码推送到 GitHub/GitLab/Bitbucket
2. 登录 [Netlify](https://netlify.com)
3. 点击 "New site from Git"
4. 选择代码仓库
5. 设置构建配置：
   - Build command: `npm run build`
   - Publish directory: `dist`
6. 添加环境变量：
   - `VITE_SUPABASE_URL`: 你的 Supabase URL
   - `VITE_SUPABASE_ANON_KEY`: 你的 Supabase Anon Key

#### 方法二：拖拽部署
1. 运行 `npm run build`
2. 将 `dist` 文件夹拖拽到 Netlify 部署页面

### 环境变量配置
在 Netlify 的 Site settings > Environment variables 中添加：
```
VITE_SUPABASE_URL=your_supabase_project_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
```

## 🎨 项目特色

### 响应式设计
- 支持桌面端和移动端
- 自适应布局
- 触摸友好的交互

### 现代化 UI
- 使用 Element Plus 组件库
- 渐变色背景
- 卡片式布局
- 平滑动画效果

### 数据管理
- 实时数据同步
- 表单验证
- 错误处理
- 加载状态

### 搜索筛选
- 实时搜索
- 多维度筛选
- 排序功能

## 📁 项目结构

```
book-management-system/
├── public/                 # 静态资源
│   └── _redirects         # Netlify 重定向配置
├── src/                   # 源代码
│   ├── components/        # 公共组件
│   ├── config/           # 配置文件
│   │   └── supabase.js   # Supabase 客户端配置
│   ├── router/           # 路由配置
│   │   └── index.js
│   ├── views/            # 页面组件
│   │   ├── Home.vue      # 首页
│   │   ├── Books.vue     # 图书管理
│   │   ├── Authors.vue   # 作者管理
│   │   └── Categories.vue # 分类管理
│   ├── App.vue           # 根组件
│   ├── main.js           # 入口文件
│   └── style.css         # 全局样式
├── data/                 # 数据文件
│   └── sample-data.sql   # 示例数据
├── .env.example          # 环境变量模板
├── .gitignore            # Git 忽略文件
├── README.md             # 项目文档
├── package.json          # 项目配置
├── supabase-schema.sql   # 数据库架构
├── vite.config.js        # Vite 配置
└── netlify.toml          # Netlify 配置
```

## 🎯 作业要求完成情况

✅ **使用 Supabase 作为数据库和后端服务**
- 配置了 Supabase PostgreSQL 数据库
- 实现了数据的增删改查操作
- 使用 Row Level Security (RLS) 保护数据

✅ **使用 Netlify 进行前端部署**
- 配置了 netlify.toml 部署文件
- 设置了 SPA 路由重定向
- 支持环境变量配置

✅ **至少 3 个独立页面**
1. **首页** - 统计数据展示和概览
2. **图书浏览** - 图书信息管理
3. **作者管理** - 作者信息管理
4. **分类管理** - 分类信息管理（额外功能）

✅ **至少 3 张数据表**
1. **books** - 图书信息表
2. **authors** - 作者信息表  
3. **categories** - 分类信息表

✅ **无需登录注册功能**
- 所有页面都可以直接访问
- 数据操作无权限限制（演示目的）

## 🔧 常见问题

### Q: Supabase 连接失败？
A: 检查环境变量配置是否正确，确保 Supabase URL 和 Anon Key 准确无误。

### Q: 部署后数据无法加载？
A: 确认 Netlify 环境变量已正确配置，并检查 Supabase 的 RLS 策略。

### Q: 页面路由问题？
A: 确保 `_redirects` 文件正确配置，用于 SPA 路由处理。

### Q: 构建失败？
A: 检查 `package.json` 依赖是否完整安装，运行 `npm install` 重新安装。

## 🤝 贡献指南

1. Fork 项目
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 📄 许可证

本项目仅用于学习和演示目的。

## 📞 联系方式

如有问题或建议，请通过以下方式联系：
- 项目 Issues
- 邮箱联系

---

**项目完成时间**: 2025年11月18日  
**技术栈**: Vue.js 3 + Supabase + Netlify  
**功能**: 完整的图书管理系统，满足所有作业要求