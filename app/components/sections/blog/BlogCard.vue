<template>
	<a
		:href="item?.button_url"
		target="_blank"
		class="relative z-10 overflow-hidden rounded-3xl md:rounded-[48px] p-4 md:p-8 lg:p-10 min-h-[220px] md:min-h-[400px] flex flex-col items-start bg-orange-600"
	>
		<NuxtImg :src="item?.image" alt="blog" class="absolute inset-0 w-full h-full object-cover z-[-1] pointer-events-none" />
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
