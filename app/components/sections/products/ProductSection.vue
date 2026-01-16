<template>
	<section id="products" class="container py-10 scroll-mt-20">
		<div class="flex items-center justify-between gap-5">
			<div class="flex items-center gap-2">
				<NuxtImg src="/images/scooter.svg" alt="icon" class="size-8 shrink-0" />
				<h2 class="section-title">{{ $t('products') }}</h2>
			</div>

			<button class="flex items-center gap-2 bg-orange px-3 py-2 rounded-xl sm:rounded-full transition active:scale-95 group">
				<span class="hidden sm:block text-xl font-bold"> {{ $t('view_all') }} </span>
				<NuxtImg src="/images/arrow-up-right.svg" class="size-6 shrink-0" />
			</button>
		</div>
		<div class="mt-4 -mx-4 px-4 flex gap-3 overflow-x-auto whitespace-nowrap scroll-smooth no-scrollbar">
			<template v-if="categoriesLoading">
				<div v-for="n in 4" :key="n" class="skeleton shrink-0 w-24 h-10 rounded-xl"></div>
			</template>
			<template v-else>
				<button
					v-for="cat in categories"
					:key="cat.id"
					:class="[
						'shrink-0 px-3 py-2 rounded-xl text-base font-bold leading-130 text-[#0E0F11] transition-300 active:scale-95',
						activeCategory === cat.id ? 'bg-gradient-to-b from-[#FF834B] to-[#FF4E13] text-white' : 'bg-dark-4 text-white hover:bg-dark-4/50'
					]"
					@click="activeCategory = cat.id"
				>
					{{ cat.name }}
				</button>
			</template>
		</div>

		<transition name="fade" mode="out-in">
			<div :key="loading" class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-3 gap-4 md:gap-6 mt-6">
				<template v-if="productsLoading">
					<ProductLoading v-for="n in 3" :key="n" />
				</template>

				<template v-else>
					<ProductCard v-for="item in products" :key="item.id" :item="item" />
				</template>
			</div>
		</transition>

		<div v-if="!productsLoading && products.length === 0" class="flex flex-col items-center justify-center text-center w-full mx-auto py-10">
			<NuxtImg src="/images/empty.png" alt="no products" class="mx-auto mb-4" />
			<div class="flex flex-col gap-1">
				<h3 class="text-2xl lg:text-[28px] !leading-130 font-bold">{{ $t('no_products_title') }}</h3>
				<p class="text-xs leading-130">{{ $t('delivery_description') }}</p>
			</div>
		</div>
	</section>
</template>

<script setup>
import ProductCard from './ProductCard.vue'
import ProductLoading from './ProductLoading.vue'

// const { t } = useI18n()

const categoriesLoading = ref(false)
const productsLoading = ref(false)

const categories = ref([])
const products = ref([])

const activeCategory = ref(null)

const fetchCategories = async () => {
	try {
		categoriesLoading.value = true
		const response = await useApi().$get('categories/')
		const list = response?.results || []
		const allCategory = {
			id: 'all',
			name: 'All'
		}
		categories.value = [allCategory, ...list]
		activeCategory.value = allCategory.id
	} catch (err) {
		console.error('Failed to fetch categories:', err)
	} finally {
		categoriesLoading.value = false
	}
}

const fetchProducts = async (category) => {
	try {
		productsLoading.value = true
		const response = await useApi().$get('products/', {
			params: {
				page_size: 8,
				...(category && category !== 'all' && { category })
			}
		})
		products.value = response?.results || []
	} catch (err) {
		console.error('Failed to fetch products:', err)
	} finally {
		productsLoading.value = false
	}
}

watch(activeCategory, (newCategory) => {
	if (newCategory) {
		products.value = []
		fetchProducts(newCategory)
	}
})

onMounted(() => {
	fetchCategories()
})
</script>

<style scoped></style>
