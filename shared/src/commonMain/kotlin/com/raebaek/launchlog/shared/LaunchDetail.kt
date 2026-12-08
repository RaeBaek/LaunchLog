package com.raebaek.launchlog.shared

class LaunchDetail(
    val id: String,
    val name: String,
    val launchTime: String?,
    val status: String?,
    val launchServiceProviderName: String?,
    val padName: String?,
    val missionDescription: String?,
    val imageUrl: String? = null,
    val imageCredit: String? = null,
)
