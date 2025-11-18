import { createRouter, createWebHistory } from 'vue-router'
import Home from '../views/Home.vue'
import Books from '../views/Books.vue'
import Authors from '../views/Authors.vue'
import Categories from '../views/Categories.vue'

const routes = [
  {
    path: '/',
    name: 'Home',
    component: Home,
    meta: { title: '首页' }
  },
  {
    path: '/books',
    name: 'Books',
    component: Books,
    meta: { title: '图书浏览' }
  },
  {
    path: '/authors',
    name: 'Authors',
    component: Authors,
    meta: { title: '作者管理' }
  },
  {
    path: '/categories',
    name: 'Categories',
    component: Categories,
    meta: { title: '分类管理' }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  document.title = `${to.meta.title} - 书籍管理系统`
  next()
})

export default router