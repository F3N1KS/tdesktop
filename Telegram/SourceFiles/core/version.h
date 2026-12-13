/*
This file is part of Telegram Desktop,
the official desktop application for the Telegram messaging service.

For license and copyright information please follow this link:
https://github.com/telegramdesktop/tdesktop/blob/master/LEGAL
*/
#pragma once

#include "base/const_string.h"

#define TDESKTOP_REQUESTED_ALPHA_VERSION (0ULL)

#ifdef TDESKTOP_ALLOW_CLOSED_ALPHA
#define TDESKTOP_ALPHA_VERSION TDESKTOP_REQUESTED_ALPHA_VERSION
#else // TDESKTOP_ALLOW_CLOSED_ALPHA
#define TDESKTOP_ALPHA_VERSION (0ULL)
#endif // TDESKTOP_ALLOW_CLOSED_ALPHA

// used in Updater.cpp and Setup.iss for Windows
constexpr auto AppId = "{62606ADF-DF45-4D4A-A9E5-8DB2498A7B46}"_cs;
constexpr auto AppNameOld = "CustomGram Legacy"_cs;
constexpr auto AppName = "CustomGram DEV"_cs;
#ifdef CUSTOMGRAM_API_TEST
constexpr auto AppFile = "CustomGramTest"_cs;
#else
constexpr auto AppFile = "CustomGram"_cs;
#endif
constexpr auto AppVersion = 7005003;
constexpr auto AppVersionStr = "7.5.3";
constexpr auto AppBetaVersion = false;
constexpr auto AppAlphaVersion = TDESKTOP_ALPHA_VERSION;
