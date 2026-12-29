package com.bruce32.psnprofileviewer.trophylist

sealed class TrophyListUpdate {
    object Loading : TrophyListUpdate()
    object NoDataProvider : TrophyListUpdate()
    class Items(val viewModels: List<TrophyViewModel>): TrophyListUpdate()
}
