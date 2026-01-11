export default async () => {
	return await useApi()
		.$get('/common/FrontendTranslations/', { headers: { 'Accept-Language': 'en' } })
		.then((res) => res.data)
}
