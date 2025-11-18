<template>
  <div class="authors">
    <!-- 搜索栏 -->
    <div class="search-section">
      <el-input
        v-model="searchQuery"
        placeholder="搜索作者姓名..."
        prefix-icon="Search"
        @input="filterAuthors"
        clearable
      />
      <el-button type="primary" @click="showAddAuthor">
        <el-icon><Plus /></el-icon>
        添加作者
      </el-button>
    </div>

    <!-- 作者列表 -->
    <div class="authors-container" v-loading="loading">
      <div class="authors-grid">
        <div 
          v-for="author in filteredAuthors" 
          :key="author.id" 
          class="author-card"
        >
          <div class="author-header">
            <div class="author-avatar">
              <el-avatar :size="80" :src="author.avatar_url">
                <el-icon><User /></el-icon>
              </el-avatar>
            </div>
            <div class="author-actions">
              <el-button type="primary" size="small" @click="editAuthor(author)">
                <el-icon><Edit /></el-icon>
              </el-button>
              <el-button type="danger" size="small" @click="deleteAuthor(author)">
                <el-icon><Delete /></el-icon>
              </el-button>
            </div>
          </div>
          <div class="author-info">
            <h3>{{ author.name }}</h3>
            <p class="nationality">
              <el-icon><Location /></el-icon>
              {{ author.nationality || '未知国籍' }}
            </p>
            <p class="birth-date">
              <el-icon><Calendar /></el-icon>
              {{ author.birth_date || '未知出生日期' }}
            </p>
            <p class="bio">{{ author.bio || '暂无简介' }}</p>
            <div class="stats">
              <div class="stat-item">
                <span class="stat-value">{{ author.book_count || 0 }}</span>
                <span class="stat-label">图书数量</span>
              </div>
            </div>
          </div>
        </div>
      </div>
      
      <!-- 空状态 -->
      <el-empty 
        v-if="filteredAuthors.length === 0 && !loading"
        description="暂无作者数据"
      />
    </div>

    <!-- 添加/编辑作者对话框 -->
    <el-dialog 
      v-model="dialogVisible" 
      :title="isEditing ? '编辑作者' : '添加作者'"
      width="600px"
    >
      <el-form :model="authorForm" :rules="formRules" ref="authorFormRef" label-width="80px">
        <el-form-item label="姓名" prop="name">
          <el-input v-model="authorForm.name" placeholder="请输入作者姓名" />
        </el-form-item>
        <el-form-item label="国籍">
          <el-input v-model="authorForm.nationality" placeholder="请输入国籍" />
        </el-form-item>
        <el-form-item label="出生日期">
          <el-date-picker
            v-model="authorForm.birth_date"
            type="date"
            placeholder="选择出生日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
          />
        </el-form-item>
        <el-form-item label="头像URL">
          <el-input v-model="authorForm.avatar_url" placeholder="请输入头像图片URL" />
        </el-form-item>
        <el-form-item label="简介">
          <el-input 
            v-model="authorForm.bio" 
            type="textarea" 
            :rows="4"
            placeholder="请输入作者简介"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="primary" @click="saveAuthor">确定</el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { supabase } from '@/config/supabase'
import { Search, Plus, Edit, Delete, User, Location, Calendar } from '@element-plus/icons-vue'

const loading = ref(true)
const authors = ref([])
const searchQuery = ref('')
const dialogVisible = ref(false)
const isEditing = ref(false)
const authorForm = ref({
  name: '',
  nationality: '',
  birth_date: '',
  avatar_url: '',
  bio: ''
})

const authorFormRef = ref()

const formRules = {
  name: [{ required: true, message: '请输入作者姓名', trigger: 'blur' }]
}

const filteredAuthors = computed(() => {
  return authors.value.filter(author =>
    author.name.toLowerCase().includes(searchQuery.value.toLowerCase())
  )
})

const fetchAuthors = async () => {
  try {
    const { data, error } = await supabase
      .from('authors')
      .select(`
        *,
        books(count)
      `)
      .order('name')
    
    if (error) throw error
    
    authors.value = data.map(author => ({
      ...author,
      book_count: author.books?.length || 0
    }))
  } catch (error) {
    console.error('获取作者数据失败:', error)
    ElMessage.error('获取作者数据失败')
  }
}

const filterAuthors = () => {
  // 搜索功能已通过 computed 属性实现
}

const showAddAuthor = () => {
  isEditing.value = false
  authorForm.value = {
    name: '',
    nationality: '',
    birth_date: '',
    avatar_url: '',
    bio: ''
  }
  dialogVisible.value = true
}

const editAuthor = (author) => {
  isEditing.value = true
  authorForm.value = { ...author }
  dialogVisible.value = true
}

const saveAuthor = async () => {
  try {
    await authorFormRef.value.validate()
    
    const authorData = {
      ...authorForm.value,
      updated_at: new Date().toISOString()
    }
    
    let error
    if (isEditing.value) {
      const { error: updateError } = await supabase
        .from('authors')
        .update(authorData)
        .eq('id', authorForm.value.id)
      error = updateError
    } else {
      authorData.created_at = new Date().toISOString()
      const { error: insertError } = await supabase
        .from('authors')
        .insert(authorData)
      error = insertError
    }
    
    if (error) throw error
    
    ElMessage.success(isEditing.value ? '作者更新成功' : '作者添加成功')
    dialogVisible.value = false
    fetchAuthors()
  } catch (error) {
    console.error('保存作者失败:', error)
    ElMessage.error('保存作者失败')
  }
}

const deleteAuthor = async (author) => {
  try {
    // 检查是否有关联的图书
    const { data: books } = await supabase
      .from('books')
      .select('count')
      .eq('author_id', author.id)
    
    if (books && books.length > 0) {
      ElMessage.warning('该作者下还有图书，无法删除')
      return
    }
    
    await ElMessageBox.confirm(
      `确定要删除作者 ${author.name} 吗？`,
      '确认删除',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )
    
    const { error } = await supabase
      .from('authors')
      .delete()
      .eq('id', author.id)
    
    if (error) throw error
    
    ElMessage.success('作者删除成功')
    fetchAuthors()
  } catch (error) {
    if (error !== 'cancel') {
      console.error('删除作者失败:', error)
      ElMessage.error('删除作者失败')
    }
  }
}

onMounted(async () => {
  loading.value = true
  await fetchAuthors()
  loading.value = false
})
</script>

<style scoped>
.authors {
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

.search-section .el-input {
  flex: 1;
}

.authors-container {
  background: white;
  border-radius: 12px;
  padding: 20px;
  min-height: 400px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
}

.authors-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 20px;
}

.author-card {
  border: 1px solid #eee;
  border-radius: 12px;
  overflow: hidden;
  transition: all 0.3s ease;
  background: #fafafa;
}

.author-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}

.author-header {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.author-avatar {
  display: flex;
  align-items: center;
  justify-content: center;
}

.author-actions {
  display: flex;
  gap: 5px;
}

.author-actions .el-button {
  background: rgba(255, 255, 255, 0.2);
  border-color: rgba(255, 255, 255, 0.3);
  color: white;
}

.author-actions .el-button:hover {
  background: rgba(255, 255, 255, 0.3);
}

.author-info {
  padding: 20px;
}

.author-info h3 {
  margin: 0 0 15px 0;
  font-size: 20px;
  color: #333;
  text-align: center;
}

.author-info .nationality,
.author-info .birth-date {
  margin: 8px 0;
  color: #666;
  font-size: 14px;
  display: flex;
  align-items: center;
  gap: 5px;
}

.author-info .bio {
  margin: 15px 0;
  color: #666;
  font-size: 14px;
  line-height: 1.5;
  text-align: center;
  min-height: 40px;
}

.stats {
  display: flex;
  justify-content: center;
  margin-top: 20px;
  padding-top: 15px;
  border-top: 1px solid #eee;
}

.stat-item {
  text-align: center;
}

.stat-value {
  display: block;
  font-size: 24px;
  font-weight: bold;
  color: #764ba2;
}

.stat-label {
  display: block;
  font-size: 12px;
  color: #999;
  margin-top: 5px;
}

@media (max-width: 768px) {
  .search-section {
    flex-direction: column;
    align-items: stretch;
  }
  
  .authors-grid {
    grid-template-columns: 1fr;
  }
}
</style>