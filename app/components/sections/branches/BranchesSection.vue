<template>
	<div class="relative">
		<Tabs v-model="activeTab" class="container px-4 block md:hidden" :tabs="tabs" @change="handleTabChange" />

		<div v-show="!isMobile || (isMobile && activeTab === 1)" class="max-md:container md:absolute top-16 md:top-16 bottom-0 left-2 right-2 md:left-32 z-[5] pointer-events-none">
			<div
				class="bg-dark-3 border-2 border-white/10 p-5 sm:px-5  max-w-[516px] h-auto md:max-h-[calc(100%-4rem)] no-scrollbar overflow-y-auto rounded-[32px] pointer-events-auto shadow-[0_305px_85px_0_rgba(0,0,0,0),0_195px_78px_0_rgba(0,0,0,0),0_110px_66px_0_rgba(0,0,0,0.01),0_49px_49px_0_rgba(0,0,0,0.02),0_12px_27px_0_rgba(0,0,0,0.02)] ]"
			>
				<div class="flex flex-col gap-3">
					<template v-if="isPending">
						<BranchCardLoading v-for="key in 3" :key="key" />
					</template>
					<template v-else>
						<BranchCard v-for="(branch, index) in branchesData" :key="index" :branch="branch" :is-active="activeBranchId === branch.id" @click="focusOnBranch" />
					</template>
				</div>
			</div>
		</div>

		<!-- Map -->
		<div v-show="!isMobile || (isMobile && activeTab === 0)" class="yandex-map-container relative container z-0 overflow-hidden max-md:rounded-[20px] rounded-[48px]">
			<div ref="mapContainer" class="map-container max-md:rounded-[20px] rounded-[48px]"></div>
		</div>
		
		<BranchModal v-model="branchModal" :branch="selectedBranch" />
	</div>
</template>

<script setup lang="ts">
import BranchCard from './BranchCard.vue'
import BranchCardLoading from './BranchCardLoading.vue'
import BranchModal from './BranchModal.vue'

const { t } = useI18n()

interface Props {
	center?: [number, number]
	zoom?: number
	width?: string
	height?: string
	apiKey?: string
}

const props = withDefaults(defineProps<Props>(), {
	center: () => [41.327107, 69.234937],
	zoom: 14,
	width: '100%',
	height: 'auto',
	apiKey: '05181cd4-e8a6-43c1-8365-8653993c01c3'
})

const isMobile = computed(() => useWindowSize().width.value < 768)

const branchesData = ref([])

const tabs = computed(() => [
	{ label: t('map_view'), value: 'tab1' },
	{ label: t('list_of_branches'), value: 'tab2' }
])
const handleTabChange = (index: number, tab: any) => {
	console.log('Tab changed:', index, tab)
}

const activeTab = ref(0)
const isPending = ref(false)
const branchModal = ref(false)
const selectedBranch = ref(null)
const showBranchModal = (branch: any) => {
	selectedBranch.value = branch
	branchModal.value = true
}
const fetchBranches = async () => {
	try {
		isPending.value = true
		const response = await useApi().$get('locations/')
		branchesData.value = response?.results || []
	} catch (error) {
		console.error('Error fetching branches:', error)
		branchesData.value = null
		isPending.value = false
	} finally {
		isPending.value = false
	}
}

const mapContainer = ref<HTMLElement>()
let map: any = null
let ymaps: any = null
let markers: any[] = []
let activeMarker: any = null
const activeBranchId = ref<number | null>(null)

const createMarkerSVG = (color: string) => {
	return btoa(`
<svg width="46" height="59" viewBox="0 0 46 59" fill="none" xmlns="http://www.w3.org/2000/svg">
<ellipse opacity="0.16" cx="22.9414" cy="56.0532" rx="8" ry="2" fill="none"/>
<mask id="path-2-inside-1_1866_1081" fill="white">
<path d="M23 0C35.7025 0 46 10.1765 46 22.7295C45.9999 32.3145 39.9959 40.5122 31.502 43.8535L24.7119 55.0391C23.9331 56.3218 22.0708 56.3218 21.292 55.0391L14.502 43.8555C6.00627 40.515 0.000108337 32.3157 0 22.7295C0 10.1766 10.2977 0.00021597 23 0Z"/>
</mask>
<path d="M23 0C35.7025 0 46 10.1765 46 22.7295C45.9999 32.3145 39.9959 40.5122 31.502 43.8535L24.7119 55.0391C23.9331 56.3218 22.0708 56.3218 21.292 55.0391L14.502 43.8555C6.00627 40.515 0.000108337 32.3157 0 22.7295C0 10.1766 10.2977 0.00021597 23 0Z" fill="${color}"/>
<path d="M23 0V-2H23L23 0ZM46 22.7295L48 22.7295V22.7295H46ZM31.502 43.8535L30.7698 41.9923L30.1422 42.2392L29.7923 42.8157L31.502 43.8535ZM24.7119 55.0391L26.4215 56.077L26.4216 56.0769L24.7119 55.0391ZM21.292 55.0391L19.5824 56.077L19.5824 56.077L21.292 55.0391ZM14.502 43.8555L16.2115 42.8175L15.8615 42.241L15.2338 41.9942L14.502 43.8555ZM0 22.7295H-2V22.7295L0 22.7295ZM23 0V2C34.6203 2 44 11.3033 44 22.7295H46H48C48 9.04968 36.7847 -2 23 -2V0ZM46 22.7295L44 22.7295C43.9999 31.4535 38.5357 38.9374 30.7698 41.9923L31.502 43.8535L32.2341 45.7147C41.456 42.087 47.9999 33.1754 48 22.7295L46 22.7295ZM31.502 43.8535L29.7923 42.8157L23.0023 54.0012L24.7119 55.0391L26.4216 56.0769L33.2116 44.8913L31.502 43.8535ZM24.7119 55.0391L23.0023 54.0011H23.0016L21.292 55.0391L19.5824 56.077C21.14 58.6425 24.8639 58.6425 26.4215 56.077L24.7119 55.0391ZM21.292 55.0391L23.0016 54.0011L16.2115 42.8175L14.502 43.8555L12.7924 44.8934L19.5824 56.077L21.292 55.0391ZM14.502 43.8555L15.2338 41.9942C7.46627 38.94 2.0001 31.4546 2 22.7295L0 22.7295L-2 22.7295C-1.99988 33.1768 4.54627 42.09 13.7701 45.7168L14.502 43.8555ZM0 22.7295H2C2 11.3035 11.3799 2.0002 23 2L23 0L23 -2C9.21551 -1.99977 -2 9.04978 -2 22.7295H0Z" fill="url(#paint0_linear_1866_1081)" fill-opacity="0.2" mask="url(#path-2-inside-1_1866_1081)"/>
<path d="M12.999 30.6595V15.0004H26.0273C30.0465 14.9447 33.0285 18.5771 32.9988 22.83C33.0285 27.1067 30.0465 30.7152 26.0273 30.6595H12.999ZM15.3319 28.833H25.3208C25.3834 28.8339 25.4455 28.8332 25.5074 28.8317C25.8541 28.821 26.1689 28.8057 26.5068 28.7627L20.8421 22.1695L22.8528 26.0624H18.8706V19.5977H24.2492C25.9085 19.5747 27.1315 21.0743 27.1273 22.8301C27.1257 23.528 27.0463 23.9982 26.7146 24.5334L21.2909 21.7379L28.7668 27.4821C29.9547 26.3709 30.6789 24.6823 30.6658 22.8301C30.6887 19.5693 28.4025 16.7844 25.3208 16.8271H15.3319V28.833Z" fill="white"/>
<defs>
<linearGradient id="paint0_linear_1866_1081" x1="23.0005" y1="0" x2="23.0005" y2="56.0011" gradientUnits="userSpaceOnUse">
<stop offset="0.17354" stop-color="white"/>
<stop offset="0.66057" stop-color="white" stop-opacity="0"/>
</linearGradient>
</defs>
</svg>
`)
}

const resetAllMarkers = () => {
	markers.forEach((marker) => {
		marker.options.set('iconImageHref', 'data:image/svg+xml;base64,' + createMarkerSVG('#020D17'))
	})
}

const focusOnBranch = (branch: any) => {
	if (isMobile.value) {
		showBranchModal(branch)
		return
	}
	if (activeBranchId.value === branch.id) {
		showBranchModal(branch)
		return
	}
	if (!map || !branch) return

	// Set active branch
	activeBranchId.value = branch.id

	// Find coordinates for the branch
	const lat = branch.latitude || branch.lat || branch.coordinates?.lat
	const lng = branch.longitude || branch.lng || branch.coordinates?.lng

	if (lat && lng) {
		// Reset all markers to blue
		resetAllMarkers()

		// Find the corresponding marker and make it red
		const targetMarker = markers.find((marker) => {
			const markerCoords = marker.geometry.getCoordinates()
			return Math.abs(markerCoords[0] - lat) < 0.0001 && Math.abs(markerCoords[1] - lng) < 0.0001
		})

		if (targetMarker) {
			targetMarker.options.set('iconImageHref', 'data:image/svg+xml;base64,' + createMarkerSVG('#FF541A'))
			activeMarker = targetMarker
		}

		// Focus on the branch location
		map.setCenter([lat, lng], 16, {
			duration: 500
		})
	}
}

const initMap = () => {
	if (!window.ymaps) {
		console.error('Yandex Maps API not loaded')
		return
	}

	ymaps = window.ymaps
	ymaps.ready(() => {
		if (mapContainer.value) {
			map = new ymaps.Map(mapContainer.value, {
				center: props.center,
				zoom: props.zoom,
				controls: [],
				copyrights: false,
				suppressMapOpenBlock: true
			})

			// Add markers from API data
			if (branchesData.value && Array.isArray(branchesData.value)) {
				branchesData.value.forEach((branch: any, index: number) => {
					// Check for different possible coordinate field names
					const lat = branch.latitude || branch.lat || branch.coordinates?.lat
					const lng = branch.longitude || branch.lng || branch.coordinates?.lng

					if (lat && lng) {
						// Create custom marker based on Figma design
						const customMarker = new ymaps.Placemark(
							[lat, lng],
							{
								iconContent: `
                                <div style="
                                    position: absolute;
                                    top: -4px;
                                    left: 50%;
                                    transform: translateX(-50%) translateY(-100%);
                                    background: rgba(255, 255, 255, 0.9);
                                    backdrop-filter: blur(6px);
                                    padding: 8px 12px;
                                    border-radius: 100px;
                                    font-family: 'Inter', sans-serif;
                                    font-size: 13px;
                                    font-weight: 400;
                                    color: #1C2329;
                                    white-space: nowrap;
                                    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
                                    pointer-events: none;
                                ">
                                    <div style="
                                        line-height: 9px;
                                        height: 9px;
                                    ">
                                        ${branch.name || 'Everest Branch'}
                                    </div>
                                </div>
                            `
							},
							{
								iconLayout: 'default#imageWithContent',
								iconImageHref: 'data:image/svg+xml;base64,' + createMarkerSVG('#020D17'),
								iconImageSize: [46, 56],
								iconImageOffset: [-23, -56],
								iconContentOffset: [0, 0],
								iconContentSize: [46, 56]
							}
						)

						// Add click event to marker
						customMarker.events.add('click', () => {
							if (isMobile.value) {
								showBranchModal(branch)
								return
							}
							if (activeBranchId.value === branch.id) {
								showBranchModal(branch)
								return
							}
							// Set active branch ID to make card active
							activeBranchId.value = branch.id

							// Reset all markers to blue
							resetAllMarkers()

							// Change clicked marker to red
							customMarker.options.set('iconImageHref', 'data:image/svg+xml;base64,' + createMarkerSVG('#FF541A'))

							// Focus on the clicked marker
							map.setCenter([lat, lng], 16, {
								duration: 500
							})

							// Store active marker
							activeMarker = customMarker
						})

						// Store marker in array
						markers.push(customMarker)

						map.geoObjects.add(customMarker)
					} else {
						console.log(`Branch ${index} missing coordinates:`, { lat, lng })
					}
				})
			} else {
				console.log('No valid branches data found')
				// Add a fallback marker to test if map is working
				const fallbackMarker = new ymaps.Placemark(
					props.center,
					{
						balloonContent: 'Fallback marker - API data not available'
					},
					{
						preset: 'islands#blueDotIcon'
					}
				)
				map.geoObjects.add(fallbackMarker)
			}
		}
	})
}

const loadYandexMapsAPI = () => {
	if (window.ymaps) {
		initMap()
		return
	}

	const script = document.createElement('script')
	script.src = `https://api-maps.yandex.ru/2.1/?apikey=${props.apiKey}&lang=en_US`
	script.async = true
	script.onload = () => {
		initMap()
	}
	script.onerror = () => {
		console.error('Failed to load Yandex Maps API')
	}
	document.head.appendChild(script)
}

onMounted(async () => {
	await fetchBranches()
	loadYandexMapsAPI()
})

onUnmounted(() => {
	if (map) {
		map.destroy()
	}
})

declare global {
	interface Window {
		ymaps: any
	}
}
</script>

<style scoped>
.yandex-map-container {
	width: v-bind(width);
	aspect-ratio: 1440 / 650;
	height: auto;
	max-height: 650px;
}

@media screen and (max-width: 768px) {
	.yandex-map-container {
		height: calc(100vh - 200px);
	}
}

.map-container {
	width: 100%;
	height: 100%;
	overflow: hidden;
}

.no-scrollbar::-webkit-scrollbar {
	display: none;
}

.no-scrollbar {
	-ms-overflow-style: none; /* IE, Edge */
	scrollbar-width: none; /* Firefox */
}
</style>
