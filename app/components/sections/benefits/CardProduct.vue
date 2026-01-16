<template>
	<div ref="cardRef" class="bg-dark-1 border-2 border-white/10 p-6 sm:p-7 lg:p-8 relative z-1 overflow-hidden w-full h-full rounded-[32px] sm:rounded-[40px] lg:rounded-[48px]">
		<div class="flex flex-col items-start gap-2 max-w-[358px] w-full">
			<h3 class="text-lg md:text-2xl lg:text-3xl !leading-140 font-extrabold font-adero-trial">
				<h3>
					<span class="font-bold text-orange text-[48px]">{{ $t('quality_charger').split(' ')[0] + ' ' }} </span>
					<span class="text-orange font-adero-trial"> {{ $t('quality_charger').split(' ')[1] + ' ' }} </span>
					<span class=""> {{ $t('quality_charger').split(' ').slice(2).join(' ') }} </span>
				</h3>
			</h3>
			<p class="text-sm md:text-base lg:text-xl !leading-140">
				{{ $t('quality_charger_description') }}
			</p>
		</div>
		<NuxtImg src="/images/benefits-brand-bg-logo.svg" alt="Logo" class="absolute top-6 right-0 w-[445px]" />
		<NuxtImg src="/images/benefits-product.webp" alt="overlay" class="lg:block hidden absolute w-[420px] aspect-square right-0 -bottom-0 z-0" />
	</div>
</template>

<script setup></script>
