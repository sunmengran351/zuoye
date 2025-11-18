import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

// 临时模拟数据，用于演示
const mockBooks = [
  {
    id: '1',
    title: '射雕英雄传',
    author_id: '1',
    category_id: '1',
    authors: { name: '金庸' },
    categories: { name: '文学小说' },
    rating: 4.8,
    isbn: '9787108009999',
    description: '金庸经典武侠小说，讲述了郭靖的成长历程',
    created_at: '2024-01-01T00:00:00Z'
  },
  {
    id: '2',
    title: '哈利波特与魔法石',
    author_id: '2',
    category_id: '2',
    authors: { name: 'J.K.罗琳' },
    categories: { name: '科幻奇幻' },
    rating: 4.7,
    isbn: '9787020033430',
    description: '哈利波特系列第一部，讲述了哈利发现自己是巫师的故事',
    created_at: '2024-01-02T00:00:00Z'
  },
  {
    id: '3',
    title: '挪威的森林',
    author_id: '3',
    category_id: '1',
    authors: { name: '村上春树' },
    categories: { name: '文学小说' },
    rating: 4.2,
    isbn: '9787544217031',
    description: '村上春树代表作，描写了大学生渡边的爱情故事',
    created_at: '2024-01-03T00:00:00Z'
  }
]

const mockAuthors = [
  {
    id: '1',
    name: '金庸',
    nationality: '中国',
    birth_date: '1924-03-10',
    bio: '香港著名武侠小说家，被誉为武侠小说大师',
    books: [],
    created_at: '2024-01-01T00:00:00Z'
  },
  {
    id: '2',
    name: 'J.K.罗琳',
    nationality: '英国',
    birth_date: '1965-07-31',
    bio: '英国著名作家，哈利波特系列作者',
    books: [],
    created_at: '2024-01-01T00:00:00Z'
  },
  {
    id: '3',
    name: '村上春树',
    nationality: '日本',
    birth_date: '1949-01-12',
    bio: '日本当代著名作家',
    books: [],
    created_at: '2024-01-01T00:00:00Z'
  },
  {
    id: '4',
    name: '刘慈欣',
    nationality: '中国',
    birth_date: '1963-06-23',
    bio: '中国科幻作家，三体系列作者',
    books: [],
    created_at: '2024-01-01T00:00:00Z'
  }
]

const mockCategories = [
  {
    id: '1',
    name: '文学小说',
    description: '各类文学小说作品',
    icon: 'Document',
    color: '#e74c3c',
    books: [],
    created_at: '2024-01-01T00:00:00Z'
  },
  {
    id: '2',
    name: '科幻奇幻',
    description: '科幻和奇幻类图书',
    icon: 'ReadingLamp',
    color: '#3498db',
    books: [],
    created_at: '2024-01-01T00:00:00Z'
  },
  {
    id: '3',
    name: '历史传记',
    description: '历史和传记类图书',
    icon: 'Document',
    color: '#f39c12',
    books: [],
    created_at: '2024-01-01T00:00:00Z'
  },
  {
    id: '4',
    name: '技术编程',
    description: '计算机和编程相关图书',
    icon: 'DataBoard',
    color: '#2ecc71',
    books: [],
    created_at: '2024-01-01T00:00:00Z'
  }
]

// 模拟 Supabase 客户端
let useMockData = false

let supabase

try {
  if (!supabaseUrl || !supabaseAnonKey || supabaseUrl.includes('hpgmewkbncidlspjqwzs')) {
    console.log('🔧 使用模拟数据模式 - 请配置真实的 Supabase 连接')
    useMockData = true
    throw new Error('使用模拟数据')
  }
  
  supabase = createClient(supabaseUrl, supabaseAnonKey)
} catch (error) {
  console.log('📋 切换到模拟数据模式')
  useMockData = true
}

// 模拟 Supabase 客户端接口
if (useMockData) {
  supabase = {
    from: (table) => ({
      select: (columns, options) => ({
        order: (column, options) => ({
          limit: (limit) => ({
            then: (resolve) => {
              let data = []
              
              if (table === 'books') {
                data = mockBooks.slice(0, limit || 10)
              } else if (table === 'authors') {
                data = mockAuthors.slice(0, limit || 10)
              } else if (table === 'categories') {
                data = mockCategories
              }
              
              setTimeout(() => resolve({ data, error: null }), 100)
            }
          }),
          then: (resolve) => {
            let data = []
            
            if (table === 'books') {
              data = mockBooks
            } else if (table === 'authors') {
              data = mockAuthors
            } else if (table === 'categories') {
              data = mockCategories
            }
            
            setTimeout(() => resolve({ data, error: null }), 100)
          }
        }),
        then: (resolve) => {
          let data = []
          
          if (table === 'books') {
            data = mockBooks
          } else if (table === 'authors') {
            data = mockAuthors
          } else if (table === 'categories') {
            data = mockCategories
          }
          
          setTimeout(() => resolve({ data, error: null }), 100)
        }
      }),
      insert: (item) => ({
        select: () => ({
          then: (resolve) => {
            if (table === 'books') {
              const newBook = { ...item, id: Date.now().toString(), created_at: new Date().toISOString() }
              mockBooks.push(newBook)
              setTimeout(() => resolve({ data: newBook, error: null }), 100)
            } else if (table === 'authors') {
              const newAuthor = { ...item, id: Date.now().toString(), created_at: new Date().toISOString() }
              mockAuthors.push(newAuthor)
              setTimeout(() => resolve({ data: newAuthor, error: null }), 100)
            } else if (table === 'categories') {
              const newCategory = { ...item, id: Date.now().toString(), created_at: new Date().toISOString() }
              mockCategories.push(newCategory)
              setTimeout(() => resolve({ data: newCategory, error: null }), 100)
            }
          }
        })
      }),
      update: (updates) => ({
        eq: (field, value) => ({
          select: () => ({
            then: (resolve) => {
              if (table === 'books') {
                const index = mockBooks.findIndex(book => book[field] === value)
                if (index !== -1) {
                  mockBooks[index] = { ...mockBooks[index], ...updates, updated_at: new Date().toISOString() }
                  setTimeout(() => resolve({ data: mockBooks[index], error: null }), 100)
                } else {
                  setTimeout(() => resolve({ data: null, error: { message: 'Not found' } }), 100)
                }
              } else if (table === 'authors') {
                const index = mockAuthors.findIndex(author => author[field] === value)
                if (index !== -1) {
                  mockAuthors[index] = { ...mockAuthors[index], ...updates, updated_at: new Date().toISOString() }
                  setTimeout(() => resolve({ data: mockAuthors[index], error: null }), 100)
                } else {
                  setTimeout(() => resolve({ data: null, error: { message: 'Not found' } }), 100)
                }
              } else if (table === 'categories') {
                const index = mockCategories.findIndex(category => category[field] === value)
                if (index !== -1) {
                  mockCategories[index] = { ...mockCategories[index], ...updates, updated_at: new Date().toISOString() }
                  setTimeout(() => resolve({ data: mockCategories[index], error: null }), 100)
                } else {
                  setTimeout(() => resolve({ data: null, error: { message: 'Not found' } }), 100)
                }
              }
            }
          })
        })
      }),
      delete: () => ({
        eq: (field, value) => ({
          then: (resolve) => {
            if (table === 'books') {
              const index = mockBooks.findIndex(book => book[field] === value)
              if (index !== -1) {
                mockBooks.splice(index, 1)
                setTimeout(() => resolve({ data: null, error: null }), 100)
              } else {
                setTimeout(() => resolve({ data: null, error: { message: 'Not found' } }), 100)
              }
            } else if (table === 'authors') {
              const index = mockAuthors.findIndex(author => author[field] === value)
              if (index !== -1) {
                mockAuthors.splice(index, 1)
                setTimeout(() => resolve({ data: null, error: null }), 100)
              } else {
                setTimeout(() => resolve({ data: null, error: { message: 'Not found' } }), 100)
              }
            } else if (table === 'categories') {
              const index = mockCategories.findIndex(category => category[field] === value)
              if (index !== -1) {
                mockCategories.splice(index, 1)
                setTimeout(() => resolve({ data: null, error: null }), 100)
              } else {
                setTimeout(() => resolve({ data: null, error: { message: 'Not found' } }), 100)
              }
            }
          }
        })
      })
    })
  }
}

export { supabase, useMockData }