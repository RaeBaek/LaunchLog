package com.raebaek.launchlog.shared

import io.ktor.client.HttpClient
import io.ktor.client.HttpClientConfig
import io.ktor.client.plugins.HttpTimeout
import io.ktor.client.request.accept
import io.ktor.client.request.get
import io.ktor.client.request.parameter
import io.ktor.client.statement.bodyAsText
import io.ktor.http.ContentType
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

object LaunchLibraryClient {
    private val api = LaunchLibraryApi(HttpClient { configureLaunchLibraryRequests() })

    @Throws(Exception::class)
    suspend fun fetchRecentLaunches(): List<LaunchSummary> = api.fetchRecentLaunches()
}

internal fun HttpClientConfig<*>.configureLaunchLibraryRequests() {
    expectSuccess = true
    install(HttpTimeout) {
        requestTimeoutMillis = 15_000
    }
}

internal class LaunchLibraryApi(private val client: HttpClient) {
    private val json = Json { ignoreUnknownKeys = true }

    suspend fun fetchRecentLaunches(): List<LaunchSummary> {
        val response = client.get("https://ll.thespacedevs.com/2.3.0/launches/previous/") {
            accept(ContentType.Application.Json)
            parameter("limit", 20)
            parameter("ordering", "-net")
        }

        return json.decodeFromString<LaunchListResponse>(response.bodyAsText()).results.map { launch ->
            LaunchSummary(launch.id, launch.name, launch.net, launch.status?.name)
        }
    }
}

@Serializable
private data class LaunchListResponse(val results: List<LaunchResponse>)

@Serializable
private data class LaunchResponse(
    val id: String,
    val name: String,
    val net: String? = null,
    val status: LaunchStatusResponse? = null,
)

@Serializable
private data class LaunchStatusResponse(val name: String? = null)
