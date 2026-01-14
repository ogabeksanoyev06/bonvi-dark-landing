<template>
	<a :href="item?.button_url" target="_blank" rel="noopener" class="relative z-10 block overflow-hidden rounded-3xl md:rounded-[48px]">
		<NuxtImg :src="item?.image" alt="'Blog image'" class="pointer-events-none w-full h-full object-cover" loading="lazy" />
	</a>
</template>

<script setup lang="ts">
interface Props {
	item: {
		id: number
		button_url: string
		image: string
	}
}
defineProps<Props>()
</script>

<style scoped></style>
