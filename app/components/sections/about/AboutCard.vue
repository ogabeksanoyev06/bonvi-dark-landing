<template>
	<div>
		<div v-if="loading" class="flex justify-center items-center py-12">
			<div class="animate-spin rounded-full h-12 w-12 border-b-2 border-orange"></div>
		</div>
		<div v-else ref="cardRef" class="flex flex-col gap-4 lg:gap-0 md:flex-row max-w-[1184px] w-full mx-auto lg:mt-[70px]">
			<div
				class="card-1 flex flex-col gap-6 md:flex-1 md:basis-0 bg-black rounded-[32px] lg:rounded-l-[48px] lg:rounded-r-none h-auto lg:h-[330px] px-7 py-8 lg:px-10 lg:py-11 relative z-[5] overflow-hidden"
			>
				<h1 class="text-orange text-[80px] !leading-[56px] font-bold">{{ counters[0]?.formattedCount }}+</h1>
				<p class="text-xl lg:text-[32px] !leading-120 font-semibold lg:font-bold text-white">{{ stat1 }}</p>
				<NuxtImg src="/images/about-card-bg.webp" alt="decor" class="absolute inset-0 h-full w-full z-[-1]" />
			</div>
			<div class="card-2 flex flex-col gap-5 md:flex-1 md:basis-0 bg-orange rounded-[32px] lg:rounded-t-[48px] lg:rounded-b-none h-auto lg:h-[400px] lg:mt-[-70px] py-12 px-8">
				<h1 class="text-white text-6xl lg:text-[84px] !leading-130 font-bold">{{ counters[1]?.formattedCount }}+</h1>
				<p class="text-xl lg:text-[32px] !leading-120 font-bold text-white">{{ stat2 }}</p>
			</div>
			<div
				class="card-3 flex flex-col gap-6 md:flex-1 md:basis-0 bg-black rounded-[32px] lg:rounded-r-[48px] lg:rounded-l-none h-auto lg:h-[330px] px-7 py-8 lg:px-10 lg:py-11 relative z-[5] overflow-hidden"
			>
				<h1 class="text-orange text-[80px] !leading-[56px] font-bold">{{ counters[2]?.formattedCount }}+</h1>
				<p class="text-xl lg:text-[32px] !leading-120 font-semibold lg:font-bold text-white">{{ stat3 }}</p>
				<NuxtImg src="/images/about-card-bg.webp" alt="decor" class="absolute inset-0 h-full bottom-0 left-0 w-full z-[-1]" />
			</div>
		</div>
	</div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useCounter } from '~/composables/useCounter'

const loading = ref(true)
const statistics = ref([])

/* Section ref (observer uchun) */
const cardRef = ref(null)
const hasAnimated = ref(false)

/* Counters */
const counters = computed(() => {
	if (!statistics.value?.length) return []
	return statistics.value.map((item) => useCounter(item.value || 0, 2000))
})

const fetchStatistics = async () => {
	try {
		loading.value = true
		const response = await useApi().$get('statistics/')
		statistics.value = response?.results || []
	} catch (err) {
		console.error('Failed to fetch stat:', err)
	} finally {
		loading.value = false
	}
}

/* Safe computed values */
const stat1 = computed(() => statistics.value[0]?.description || '')
const stat2 = computed(() => statistics.value[1]?.description || '')
const stat3 = computed(() => statistics.value[2]?.description || '')

onMounted(async () => {
	await fetchStatistics()

	if (!cardRef.value) return

	const observer = new IntersectionObserver(
		(entries) => {
			entries.forEach((entry) => {
				if (entry.isIntersecting && !hasAnimated.value) {
					hasAnimated.value = true
					counters.value.forEach((counter) => {
						counter.animate()
					})
				}
			})
		},
		{ threshold: 0.3 }
	)

	observer.observe(cardRef.value)

	onUnmounted(() => {
		observer.disconnect()
	})
})
</script>
