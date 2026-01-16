import { useApi } from '~/composables/useApi'

const EMAIL_REGEX = /\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b/i

function escapeEmails(value) {
	if (typeof value === 'string') {
		return EMAIL_REGEX.test(value) ? value.replace(/@/g, "{'@'}") : value
	}

	if (Array.isArray(value)) {
		return value.map(escapeEmails)
	}

	if (value && typeof value === 'object') {
		return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, escapeEmails(v)]))
	}

	return value
}

export default async () => {
	const res = await useApi().$get('translations/', {
		headers: {
			'Accept-Language': 'ru',
			'Content-Type': 'application/json',
			Accept: 'application/json'
		}
	})

	return escapeEmails(res)
}
