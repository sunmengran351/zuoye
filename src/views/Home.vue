<template>
  <div class="home">
    <!-- 统计卡片 -->
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon books">
          <el-icon><Document /></el-icon>
        </div>
        <div class="stat-content">
          <h3>{{ stats.books }}</h3>
          <p>图书总数</p>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon authors">
          <el-icon><User /></el-icon>
        </div>
        <div class="stat-content">
          <h3>{{ stats.authors }}</h3>
          <p>作者数量</p>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon categories">
          <el-icon><CollectionTag /></el-icon>
        </div>
        <div class="stat-content">
          <h3>{{ stats.categories }}</h3>
          <p>分类数量</p>
        </div>
      </div>
    </div>

    <!-- 最新图书 -->
    <div class="section">
      <h2>最新图书</h2>
      <div class="books-grid" v-loading="loading">
        <div 
          v-for="book in latestBooks" 
          :key="book.id" 
          class="book-card"
          @click="viewBook(book)"
        >
          <div class="book-cover">
            <img :src="book.cover_url || '/default-book.jpg'" :alt="book.title" />
          </div>
          <div class="book-info">
            <h3>{{ book.title }}</h3>
            <p class="author">{{ book.author_name }}</p>
            <p class="category">{{ book.category_name }}</p>
            <div class="rating">
              <el-rate 
                v-model="book.rating" 
                disabled 
                show-score 
                text-color="#ff9900"
                score-template="{value}"
              />
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 热门作者 -->
    <div class="section">
      <h2>热门作者</h2>
      <div class="authors-grid" v-loading="loading">
        <div 
          v-for="author in topAuthors" 
          :key="author.id" 
          class="author-card"
          @click="$router.push('/authors')"
        >
          <div class="author-avatar">
            <el-avatar :size="80" :src="author.avatar_url">
              <el-icon><User /></el-icon>
            </el-avatar>
          </div>
          <div class="author-info">
            <h3>{{ author.name }}</h3>
            <p class="nationality">{{ author.nationality }}</p>
            <p class="book-count">{{ author.book_count }} 本图书</p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '@/config/supabase'
import { Document, User, CollectionTag } from '@element-plus/icons-vue'

const loading = ref(true)
const stats = ref({
  books: 0,
  authors: 0,
  categories: 0
})
const latestBooks = ref([])
const topAuthors = ref([])

const fetchStats = async () => {
  try {
    const [{ count: booksCount }, { count: authorsCount }, { count: categoriesCount }] = await Promise.all([
      supabase.from('books').select('*', { count: 'exact', head: true }),
      supabase.from('authors').select('*', { count: 'exact', head: true }),
      supabase.from('categories').select('*', { count: 'exact', head: true })
    ])
    
    stats.value = {
      books: booksCount || 0,
      authors: authorsCount || 0,
      categories: categoriesCount || 0
    }
  } catch (error) {
    console.error('获取统计数据失败:', error)
  }
}

const fetchLatestBooks = async () => {
  try {
    const { data, error } = await supabase
      .from('books')
      .select(`
        *,
        authors(name),
        categories(name)
      `)
      .order('created_at', { ascending: false })
      .limit(6)
    
    if (error) throw error
    
    latestBooks.value = data.map(book => ({
      ...book,
      author_name: book.authors?.name || '未知作者',
      category_name: book.categories?.name || '未分类'
    }))
  } catch (error) {
    console.error('获取最新图书失败:', error)
  }
}

const fetchTopAuthors = async () => {
  try {
    const { data, error } = await supabase
      .from('authors')
      .select(`
        *,
        books(count)
      `)
      .order('created_at', { ascending: false })
      .limit(6)
    
    if (error) throw error
    
    topAuthors.value = data.map(author => ({
      ...author,
      book_count: author.books?.length || 0
    }))
  } catch (error) {
    console.error('获取热门作者失败:', error)
  }
}

const viewBook = (book) => {
  // 这里可以实现查看图书详情的功能
  console.log('查看图书:', book)
}

onMounted(async () => {
  loading.value = true
  await Promise.all([
    fetchStats(),
    fetchLatestBooks(),
    fetchTopAuthors()
  ])
  loading.value = false
})
</script>

<style scoped>
.home {
  padding: 20px 0;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 20px;
  margin-bottom: 40px;
}

.stat-card {
  background: white;
  border-radius: 12px;
  padding: 25px;
  display: flex;
  align-items: center;
  gap: 20px;
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
  transition: all 0.3s ease;
}

.stat-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}

.stat-icon {
  width: 60px;
  height: 60px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
  color: white;
}

.stat-icon.books {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.stat-icon.authors {
  background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
}

.stat-icon.categories {
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
}

.stat-content h3 {
  font-size: 32px;
  font-weight: bold;
  margin: 0;
  color: #333;
}

.stat-content p {
  margin: 5px 0 0 0;
  color: #666;
  font-size: 14px;
}

.section {
  background: white;
  border-radius: 12px;
  padding: 30px;
  margin-bottom: 30px;
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
}

.section h2 {
  margin: 0 0 20px 0;
  color: #333;
  font-size: 24px;
}

.books-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 20px;
}

.book-card {
  border: 1px solid #eee;
  border-radius: 8px;
  overflow: hidden;
  cursor: pointer;
  transition: all 0.3s ease;
}

.book-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}

.book-cover {
  height: 120px;
  overflow: hidden;
  background: #f5f5f5;
}

.book-cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.book-info {
  padding: 15px;
}

.book-info h3 {
  margin: 0 0 8px 0;
  font-size: 16px;
  color: #333;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.book-info .author {
  margin: 0 0 5px 0;
  color: #666;
  font-size: 14px;
}

.book-info .category {
  margin: 0 0 10px 0;
  color: #999;
  font-size: 12px;
}

.authors-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
  gap: 20px;
}

.author-card {
  text-align: center;
  padding: 20px;
  border: 1px solid #eee;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.author-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}

.author-avatar {
  margin-bottom: 15px;
}

.author-info h3 {
  margin: 0 0 5px 0;
  font-size: 16px;
  color: #333;
}

.author-info .nationality {
  margin: 0 0 5px 0;
  color: #666;
  font-size: 14px;
}

.author-info .book-count {
  margin: 0;
  color: #999;
  font-size: 12px;
}

@media (max-width: 768px) {
  .stats-grid {
    grid-template-columns: 1fr;
  }
  
  .books-grid {
    grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
  }
  
  .authors-grid {
    grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
  }
}
</style>