import { useApi } from '~/composables/useApi'

function escapeEmailAddresses(obj) {
	if (typeof obj === 'string') {
		// If it looks like an email address (contains @ and .), escape the @
		if (obj.includes('@') && obj.includes('.')) {
			return obj.replace(/@/g, "{'@'}")
		}
		return obj
	}
	if (Array.isArray(obj)) {
		return obj.map(escapeEmailAddresses)
	}
	if (obj && typeof obj === 'object') {
		const result = {}
		for (const key in obj) {
			result[key] = escapeEmailAddresses(obj[key])
		}
		return result
	}
	return obj
}

export default async () => {
	const res = await useApi().$get('translations/', {
		headers: {
			'Accept-Language': 'en',
			'Content-Type': 'application/json',
			Accept: 'application/json'
		}
	})

	const plain = JSON.parse(JSON.stringify(res))
	return escapeEmailAddresses(plain)
}
