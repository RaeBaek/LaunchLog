package com.raebaek.launchlog.shared

import io.ktor.client.HttpClient
import io.ktor.client.HttpClientConfig
import io.ktor.client.plugins.HttpTimeout
import io.ktor.client.request.accept
import io.ktor.client.request.get
import io.ktor.client.request.parameter
import io.ktor.client.statement.bodyAsText
import io.ktor.http.ContentType
import io.ktor.http.encodeURLPathPart
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

private const val LAUNCHES_URL = "https://ll.thespacedevs.com/2.3.0/launches"

object LaunchLibraryClient {
    private val api = LaunchLibraryApi(HttpClient { configureLaunchLibraryRequests() })

    @Throws(Exception::class)
    suspend fun fetchRecentLaunches(): List<LaunchSummary> = api.fetchRecentLaunches()

    @Throws(Exception::class)
    suspend fun fetchLaunchDetail(launchId: String): LaunchDetail = api.fetchLaunchDetail(launchId)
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
        val response = client.get("$LAUNCHES_URL/previous/") {
            accept(ContentType.Application.Json)
            parameter("limit", 20)
            parameter("ordering", "-net")
        }

        return json.decodeFromString<LaunchListResponse>(response.bodyAsText()).results.map { launch ->
            LaunchSummary(launch.id, launch.name, launch.net, launch.status?.name)
        }
    }

    suspend fun fetchLaunchDetail(launchId: String): LaunchDetail {
        val response = client.get("$LAUNCHES_URL/${launchId.encodeURLPathPart()}/") {
            accept(ContentType.Application.Json)
        }
        val launch = json.decodeFromString<LaunchDetailResponse>(response.bodyAsText())

        return LaunchDetail(
            id = launch.id,
            name = launch.name,
            launchTime = launch.net,
            status = launch.status?.name,
            launchServiceProviderName = launch.launchServiceProvider?.name,
            padName = launch.pad?.name,
            missionDescription = launch.mission?.description,
            imageUrl = launch.image?.imageUrl,
            imageCredit = launch.image?.credit,
        )
    }
}

@Serializable
private data class LaunchListResponse(val results: List<LaunchResponse>)

@Serializable
private data class LaunchResponse(
    val id: String,
    val name: String,
    val net: String? = null,
    val status: LaunchNameResponse? = null,
)

@Serializable
private data class LaunchDetailResponse(
    val id: String,
    val name: String,
    val net: String? = null,
    val status: LaunchNameResponse? = null,
    @SerialName("launch_service_provider") val launchServiceProvider: LaunchNameResponse? = null,
    val pad: LaunchNameResponse? = null,
    val mission: LaunchMissionResponse? = null,
    val image: LaunchImageResponse? = null,
)

@Serializable
private data class LaunchNameResponse(val name: String? = null)

@Serializable
private data class LaunchMissionResponse(val description: String? = null)

@Serializable
private data class LaunchImageResponse(
    @SerialName("image_url") val imageUrl: String? = null,
    val credit: String? = null,
)
