<template>
  <div class="books">
    <!-- 搜索和筛选 -->
    <div class="search-section">
      <div class="search-bar">
        <el-input
          v-model="searchQuery"
          placeholder="搜索图书标题..."
          prefix-icon="Search"
          @input="fetchBooks"
          clearable
        />
      </div>
      <div class="filters">
        <el-select 
          v-model="selectedCategory" 
          placeholder="选择分类"
          @change="fetchBooks"
          clearable
        >
          <el-option
            v-for="category in categories"
            :key="category.id"
            :label="category.name"
            :value="category.id"
          />
        </el-select>
        <el-select 
          v-model="sortBy" 
          placeholder="排序方式"
          @change="fetchBooks"
        >
          <el-option label="最新发布" value="created_at" />
          <el-option label="标题排序" value="title" />
          <el-option label="评分排序" value="rating" />
        </el-select>
      </div>
    </div>

    <!-- 图书列表 -->
    <div class="books-container" v-loading="loading">
      <div class="books-grid">
        <div 
          v-for="book in filteredBooks" 
          :key="book.id" 
          class="book-card"
        >
          <div class="book-cover">
            <img 
              :src="book.cover_url || '/default-book.jpg'" 
              :alt="book.title"
              @error="handleImageError"
            />
          </div>
          <div class="book-info">
            <h3>{{ book.title }}</h3>
            <p class="author">作者：{{ book.author_name }}</p>
            <p class="category">分类：{{ book.category_name }}</p>
            <p class="isbn">ISBN：{{ book.isbn || '暂无' }}</p>
            <div class="rating">
              <el-rate 
                v-model="book.rating" 
                disabled 
                show-score 
                text-color="#ff9900"
                score-template="{value}"
              />
            </div>
            <p class="description">{{ book.description || '暂无描述' }}</p>
            <div class="book-actions">
              <el-button type="primary" size="small" @click="editBook(book)">
                <el-icon><Edit /></el-icon>
                编辑
              </el-button>
              <el-button type="danger" size="small" @click="deleteBook(book)">
                <el-icon><Delete /></el-icon>
                删除
              </el-button>
            </div>
          </div>
        </div>
      </div>
      
      <!-- 空状态 -->
      <el-empty 
        v-if="filteredBooks.length === 0 && !loading"
        description="暂无图书数据"
      />
    </div>

    <!-- 添加/编辑图书对话框 -->
    <el-dialog 
      v-model="dialogVisible" 
      :title="isEditing ? '编辑图书' : '添加图书'"
      width="600px"
    >
      <el-form :model="bookForm" :rules="formRules" ref="bookFormRef" label-width="80px">
        <el-form-item label="书名" prop="title">
          <el-input v-model="bookForm.title" placeholder="请输入书名" />
        </el-form-item>
        <el-form-item label="作者" prop="author_id">
          <el-select v-model="bookForm.author_id" placeholder="选择作者">
            <el-option
              v-for="author in authors"
              :key="author.id"
              :label="author.name"
              :value="author.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="分类" prop="category_id">
          <el-select v-model="bookForm.category_id" placeholder="选择分类">
            <el-option
              v-for="category in categories"
              :key="category.id"
              :label="category.name"
              :value="category.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="ISBN" prop="isbn">
          <el-input v-model="bookForm.isbn" placeholder="请输入ISBN" />
        </el-form-item>
        <el-form-item label="评分" prop="rating">
          <el-rate v-model="bookForm.rating" />
        </el-form-item>
        <el-form-item label="封面URL">
          <el-input v-model="bookForm.cover_url" placeholder="请输入封面图片URL" />
        </el-form-item>
        <el-form-item label="描述">
          <el-input 
            v-model="bookForm.description" 
            type="textarea" 
            :rows="3"
            placeholder="请输入图书描述"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="primary" @click="saveBook">确定</el-button>
        </span>
      </template>
    </el-dialog>

    <!-- 添加图书按钮 -->
    <el-button 
      type="primary" 
      class="add-btn"
      @click="showAddBook"
    >
      <el-icon><Plus /></el-icon>
      添加图书
    </el-button>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { supabase } from '@/config/supabase'
import { Search, Edit, Delete, Plus } from '@element-plus/icons-vue'

const loading = ref(true)
const books = ref([])
const authors = ref([])
const categories = ref([])
const searchQuery = ref('')
const selectedCategory = ref('')
const sortBy = ref('created_at')
const dialogVisible = ref(false)
const isEditing = ref(false)
const bookForm = ref({
  title: '',
  author_id: '',
  category_id: '',
  isbn: '',
  rating: 0,
  cover_url: '',
  description: ''
})

const bookFormRef = ref()

const formRules = {
  title: [{ required: true, message: '请输入书名', trigger: 'blur' }],
  author_id: [{ required: true, message: '请选择作者', trigger: 'change' }],
  category_id: [{ required: true, message: '请选择分类', trigger: 'change' }]
}

const filteredBooks = computed(() => {
  let result = books.value.map(book => ({
    ...book,
    author_name: book.authors?.name || '未知作者',
    category_name: book.categories?.name || '未分类'
  }))
  
  if (searchQuery.value) {
    result = result.filter(book => 
      book.title.toLowerCase().includes(searchQuery.value.toLowerCase())
    )
  }
  
  if (selectedCategory.value) {
    result = result.filter(book => book.category_id === selectedCategory.value)
  }
  
  return result.sort((a, b) => {
    if (sortBy.value === 'title') {
      return a.title.localeCompare(b.title)
    } else if (sortBy.value === 'rating') {
      return b.rating - a.rating
    } else {
      return new Date(b.created_at) - new Date(a.created_at)
    }
  })
})

const fetchBooks = async () => {
  try {
    const { data, error } = await supabase
      .from('books')
      .select(`
        *,
        authors(name),
        categories(name)
      `)
      .order('created_at', { ascending: false })
    
    if (error) throw error
    books.value = data || []
  } catch (error) {
    console.error('获取图书数据失败:', error)
    ElMessage.error('获取图书数据失败')
  }
}

const fetchAuthors = async () => {
  try {
    const { data, error } = await supabase
      .from('authors')
      .select('*')
      .order('name')
    
    if (error) throw error
    authors.value = data || []
  } catch (error) {
    console.error('获取作者数据失败:', error)
  }
}

const fetchCategories = async () => {
  try {
    const { data, error } = await supabase
      .from('categories')
      .select('*')
      .order('name')
    
    if (error) throw error
    categories.value = data || []
  } catch (error) {
    console.error('获取分类数据失败:', error)
  }
}

const showAddBook = () => {
  isEditing.value = false
  bookForm.value = {
    title: '',
    author_id: '',
    category_id: '',
    isbn: '',
    rating: 0,
    cover_url: '',
    description: ''
  }
  dialogVisible.value = true
}

const editBook = (book) => {
  isEditing.value = true
  bookForm.value = { ...book }
  dialogVisible.value = true
}

const saveBook = async () => {
  try {
    await bookFormRef.value.validate()
    
    const bookData = {
      ...bookForm.value,
      updated_at: new Date().toISOString()
    }
    
    let error
    if (isEditing.value) {
      const { error: updateError } = await supabase
        .from('books')
        .update(bookData)
        .eq('id', bookForm.value.id)
      error = updateError
    } else {
      bookData.created_at = new Date().toISOString()
      const { error: insertError } = await supabase
        .from('books')
        .insert(bookData)
      error = insertError
    }
    
    if (error) throw error
    
    ElMessage.success(isEditing.value ? '图书更新成功' : '图书添加成功')
    dialogVisible.value = false
    fetchBooks()
  } catch (error) {
    console.error('保存图书失败:', error)
    ElMessage.error('保存图书失败')
  }
}

const deleteBook = async (book) => {
  try {
    await ElMessageBox.confirm(
      `确定要删除《${book.title}》吗？`,
      '确认删除',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )
    
    const { error } = await supabase
      .from('books')
      .delete()
      .eq('id', book.id)
    
    if (error) throw error
    
    ElMessage.success('图书删除成功')
    fetchBooks()
  } catch (error) {
    if (error !== 'cancel') {
      console.error('删除图书失败:', error)
      ElMessage.error('删除图书失败')
    }
  }
}

const handleImageError = (e) => {
  e.target.src = '/default-book.jpg'
}

onMounted(async () => {
  loading.value = true
  await Promise.all([
    fetchBooks(),
    fetchAuthors(),
    fetchCategories()
  ])
  loading.value = false
})
</script>

<style scoped>
.books {
  position: relative;
}

.search-section {
  background: white;
  padding: 20px;
  border-radius: 12px;
  margin-bottom: 20px;
  display: flex;
  gap: 20px;
  align-items: center;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
}

.search-bar {
  flex: 1;
}

.filters {
  display: flex;
  gap: 10px;
}

.books-container {
  background: white;
  border-radius: 12px;
  padding: 20px;
  min-height: 400px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
}

.books-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 20px;
}

.book-card {
  border: 1px solid #eee;
  border-radius: 8px;
  overflow: hidden;
  transition: all 0.3s ease;
}

.book-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}

.book-cover {
  height: 200px;
  overflow: hidden;
  background: #f5f5f5;
}

.book-cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.book-info {
  padding: 20px;
}

.book-info h3 {
  margin: 0 0 10px 0;
  font-size: 18px;
  color: #333;
}

.book-info .author,
.book-info .category,
.book-info .isbn {
  margin: 5px 0;
  color: #666;
  font-size: 14px;
}

.rating {
  margin: 10px 0;
}

.description {
  margin: 10px 0;
  color: #666;
  font-size: 14px;
  line-height: 1.5;
  overflow: hidden;
  text-overflow: ellipsis;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
}

.book-actions {
  display: flex;
  gap: 10px;
  margin-top: 15px;
}

.add-btn {
  position: fixed;
  bottom: 30px;
  right: 30px;
  width: 60px;
  height: 60px;
  border-radius: 50%;
  font-size: 20px;
  box-shadow: 0 4px 20px rgba(118, 75, 162, 0.3);
  z-index: 1000;
}

@media (max-width: 768px) {
  .search-section {
    flex-direction: column;
    align-items: stretch;
  }
  
  .filters {
    flex-wrap: wrap;
  }
  
  .books-grid {
    grid-template-columns: 1fr;
  }
  
  .add-btn {
    bottom: 20px;
    right: 20px;
  }
}
</style>