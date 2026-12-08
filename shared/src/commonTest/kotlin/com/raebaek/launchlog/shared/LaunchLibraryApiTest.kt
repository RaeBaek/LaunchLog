package com.raebaek.launchlog.shared

import io.ktor.client.HttpClient
import io.ktor.client.engine.mock.MockEngine
import io.ktor.client.engine.mock.respond
import io.ktor.client.plugins.ServerResponseException
import io.ktor.http.ContentType
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.http.headersOf
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class LaunchLibraryApiTest {
    @Test
    fun mapsLaunchResponseToSummary() = runTest {
        val body = """
            {
                "count": 1,
                "results": [
                    {
                        "id": "launch-1",
                        "name": "Example Mission",
                        "net": "2026-12-08T02:00:00Z",
                        "status": { "id": 3, "name": "Launch Successful" }
                    }
                ]
            }
        """.trimIndent()

        withMockResponse(body) { api ->
            val launch = api.fetchRecentLaunches().single()

            assertEquals("launch-1", launch.id)
            assertEquals("Example Mission", launch.name)
            assertEquals("2026-12-08T02:00:00Z", launch.launchTime)
            assertEquals("Launch Successful", launch.status)
        }
    }

    @Test
    fun returnsEmptyListWhenResultsAreEmpty() = runTest {
        withMockResponse("""{"results": []}""") { api ->
            assertTrue(api.fetchRecentLaunches().isEmpty())
        }
    }

    @Test
    fun propagatesServiceUnavailableResponse() = runTest {
        withMockResponse(
            body = """{"detail": "Service unavailable"}""",
            status = HttpStatusCode.ServiceUnavailable,
        ) { api ->
            val error = assertFailsWith<ServerResponseException> {
                api.fetchRecentLaunches()
            }

            assertEquals(HttpStatusCode.ServiceUnavailable, error.response.status)
        }
    }

    private suspend fun withMockResponse(
        body: String,
        status: HttpStatusCode = HttpStatusCode.OK,
        verify: suspend (LaunchLibraryApi) -> Unit,
    ) {
        val client = HttpClient(MockEngine) {
            configureLaunchLibraryRequests()
            engine {
                addHandler {
                    respond(
                        content = body,
                        status = status,
                        headers = headersOf(HttpHeaders.ContentType, ContentType.Application.Json.toString()),
                    )
                }
            }
        }

        try {
            verify(LaunchLibraryApi(client))
        } finally {
            client.close()
        }
    }
}
