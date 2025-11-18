<template>
  <div class="categories">
    <!-- 操作栏 -->
    <div class="action-section">
      <el-button type="primary" @click="showAddCategory">
        <el-icon><Plus /></el-icon>
        添加分类
      </el-button>
      <el-input
        v-model="searchQuery"
        placeholder="搜索分类名称..."
        prefix-icon="Search"
        @input="filterCategories"
        clearable
        style="width: 300px;"
      />
    </div>

    <!-- 分类列表 -->
    <div class="categories-container" v-loading="loading">
      <div class="categories-grid">
        <div 
          v-for="category in filteredCategories" 
          :key="category.id" 
          class="category-card"
        >
          <div class="category-header">
            <div class="category-icon">
              <el-icon :size="40" :color="category.color || '#764ba2'">
                <component :is="getCategoryIcon(category.icon)" />
              </el-icon>
            </div>
            <div class="category-actions">
              <el-button type="primary" size="small" @click="editCategory(category)">
                <el-icon><Edit /></el-icon>
              </el-button>
              <el-button type="danger" size="small" @click="deleteCategory(category)">
                <el-icon><Delete /></el-icon>
              </el-button>
            </div>
          </div>
          <div class="category-info">
            <h3>{{ category.name }}</h3>
            <p class="description">{{ category.description || '暂无描述' }}</p>
            <div class="stats">
              <div class="stat-item">
                <span class="stat-value">{{ category.book_count || 0 }}</span>
                <span class="stat-label">图书数量</span>
              </div>
              <div class="stat-item">
                <span class="stat-value">{{ formatCategoryColor(category.color) }}</span>
                <span class="stat-label">主题色</span>
              </div>
            </div>
          </div>
        </div>
      </div>
      
      <!-- 空状态 -->
      <el-empty 
        v-if="filteredCategories.length === 0 && !loading"
        description="暂无分类数据"
      />
    </div>

    <!-- 添加/编辑分类对话框 -->
    <el-dialog 
      v-model="dialogVisible" 
      :title="isEditing ? '编辑分类' : '添加分类'"
      width="500px"
    >
      <el-form :model="categoryForm" :rules="formRules" ref="categoryFormRef" label-width="80px">
        <el-form-item label="分类名称" prop="name">
          <el-input v-model="categoryForm.name" placeholder="请输入分类名称" />
        </el-form-item>
        <el-form-item label="描述">
          <el-input 
            v-model="categoryForm.description" 
            type="textarea" 
            :rows="3"
            placeholder="请输入分类描述"
          />
        </el-form-item>
        <el-form-item label="图标">
          <el-select v-model="categoryForm.icon" placeholder="选择图标">
            <el-option
              v-for="icon in iconOptions"
              :key="icon.value"
              :label="icon.label"
              :value="icon.value"
            >
              <div style="display: flex; align-items: center; gap: 8px;">
                <el-icon><component :is="icon.value" /></el-icon>
                <span>{{ icon.label }}</span>
              </div>
            </el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="主题色">
          <el-color-picker v-model="categoryForm.color" />
        </el-form-item>
      </el-form>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="primary" @click="saveCategory">确定</el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { supabase } from '@/config/supabase'
import { 
  Plus, Edit, Delete, Search, 
  Document, Reading, CollectionTag, Notebook,
  Folder, DataBoard, FolderOpened,
  ReadingLamp, Management, School, Trophy
} from '@element-plus/icons-vue'

const loading = ref(true)
const categories = ref([])
const searchQuery = ref('')
const dialogVisible = ref(false)
const isEditing = ref(false)
const categoryForm = ref({
  name: '',
  description: '',
  icon: 'Document',
  color: '#764ba2'
})

const categoryFormRef = ref()

const iconOptions = [
  { label: '文档', value: 'Document' },
  { label: '阅读', value: 'Reading' },
  { label: '标签', value: 'CollectionTag' },
  { label: '笔记本', value: 'Notebook' },
  { label: '文件夹', value: 'Folder' },
  { label: '数据板', value: 'DataBoard' },
  { label: '打开的文件夹', value: 'FolderOpened' },
  { label: '台灯', value: 'ReadingLamp' },
  { label: '管理', value: 'Management' },
  { label: '学校', value: 'School' },
  { label: '奖杯', value: 'Trophy' }
]

const formRules = {
  name: [{ required: true, message: '请输入分类名称', trigger: 'blur' }]
}

const filteredCategories = computed(() => {
  return categories.value.filter(category =>
    category.name.toLowerCase().includes(searchQuery.value.toLowerCase())
  )
})

const fetchCategories = async () => {
  try {
    const { data, error } = await supabase
      .from('categories')
      .select(`
        *,
        books(count)
      `)
      .order('name')
    
    if (error) throw error
    
    categories.value = data.map(category => ({
      ...category,
      book_count: category.books?.length || 0
    }))
  } catch (error) {
    console.error('获取分类数据失败:', error)
    ElMessage.error('获取分类数据失败')
  }
}

const filterCategories = () => {
  // 搜索功能已通过 computed 属性实现
}

const showAddCategory = () => {
  isEditing.value = false
  categoryForm.value = {
    name: '',
    description: '',
    icon: 'Document',
    color: '#764ba2'
  }
  dialogVisible.value = true
}

const editCategory = (category) => {
  isEditing.value = true
  categoryForm.value = { ...category }
  dialogVisible.value = true
}

const saveCategory = async () => {
  try {
    await categoryFormRef.value.validate()
    
    const categoryData = {
      ...categoryForm.value,
      updated_at: new Date().toISOString()
    }
    
    let error
    if (isEditing.value) {
      const { error: updateError } = await supabase
        .from('categories')
        .update(categoryData)
        .eq('id', categoryForm.value.id)
      error = updateError
    } else {
      categoryData.created_at = new Date().toISOString()
      const { error: insertError } = await supabase
        .from('categories')
        .insert(categoryData)
      error = insertError
    }
    
    if (error) throw error
    
    ElMessage.success(isEditing.value ? '分类更新成功' : '分类添加成功')
    dialogVisible.value = false
    fetchCategories()
  } catch (error) {
    console.error('保存分类失败:', error)
    ElMessage.error('保存分类失败')
  }
}

const deleteCategory = async (category) => {
  try {
    // 检查是否有关联的图书
    const { data: books } = await supabase
      .from('books')
      .select('count')
      .eq('category_id', category.id)
    
    if (books && books.length > 0) {
      ElMessage.warning('该分类下还有图书，无法删除')
      return
    }
    
    await ElMessageBox.confirm(
      `确定要删除分类 ${category.name} 吗？`,
      '确认删除',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )
    
    const { error } = await supabase
      .from('categories')
      .delete()
      .eq('id', category.id)
    
    if (error) throw error
    
    ElMessage.success('分类删除成功')
    fetchCategories()
  } catch (error) {
    if (error !== 'cancel') {
      console.error('删除分类失败:', error)
      ElMessage.error('删除分类失败')
    }
  }
}

const getCategoryIcon = (iconName) => {
  const iconMap = {
    Document, Reading, CollectionTag, Notebook,
    Folder, DataBoard, FolderOpened,
    ReadingLamp, Management, School, Trophy
  }
  return iconMap[iconName] || Document
}

const formatCategoryColor = (color) => {
  return color ? color.substring(1, 7).toUpperCase() : '764BA2'
}

onMounted(async () => {
  loading.value = true
  await fetchCategories()
  loading.value = false
})
</script>

<style scoped>
.categories {
  position: relative;
}

.action-section {
  background: white;
  padding: 20px;
  border-radius: 12px;
  margin-bottom: 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
}

.categories-container {
  background: white;
  border-radius: 12px;
  padding: 20px;
  min-height: 400px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
}

.categories-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 20px;
}

.category-card {
  border: 1px solid #eee;
  border-radius: 12px;
  overflow: hidden;
  transition: all 0.3s ease;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
}

.category-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}

.category-header {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 25px 20px;
  background: white;
  border-bottom: 1px solid #eee;
}

.category-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 60px;
  height: 60px;
  border-radius: 50%;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.category-actions {
  display: flex;
  gap: 5px;
}

.category-info {
  padding: 20px;
}

.category-info h3 {
  margin: 0 0 15px 0;
  font-size: 20px;
  color: #333;
  text-align: center;
}

.category-info .description {
  margin: 15px 0;
  color: #666;
  font-size: 14px;
  line-height: 1.5;
  text-align: center;
  min-height: 40px;
}

.stats {
  display: flex;
  justify-content: space-around;
  margin-top: 20px;
  padding-top: 15px;
  border-top: 1px solid #ddd;
}

.stat-item {
  text-align: center;
}

.stat-value {
  display: block;
  font-size: 20px;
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
  .action-section {
    flex-direction: column;
    gap: 15px;
  }
  
  .categories-grid {
    grid-template-columns: 1fr;
  }
}
</style>