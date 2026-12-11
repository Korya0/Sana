// Item keys
const String tasbeehIdKey = 'id';
const String tasbeehTextKey = 'text';
const String tasbeehCurrentCountKey = 'current_count';
const String tasbeehTargetCountKey = 'target_count';
const String tasbeehLastUsedAtKey = 'last_used_at';
const String tasbeehIsCustomKey = 'is_custom';

// Storage envelope
const String tasbeehStorageVersionKey = 'version';
const String tasbeehStorageItemsKey = 'items';
const int currentTasbeehSchemaVersion = 1;

// Counter limits
const int tasbeehMaxCount = 9999;
const int tasbeehTargetCountMaxDigits = 4;
const int tasbeehTextMaxLength = 500;
const int tasbeehFreeModeCeiling = 999;
const int tasbeehFreeModeReset = 1000;

// Dot ring rendering
const int tasbeehDotCount = 33;
const double tasbeehDotGapFactor = 1.55;
const double tasbeehMaxDotSize = 9;
const double tasbeehMinDotSize = 2;
const double tasbeehEnterRise = 8;
const double tasbeehChipRise = 6;
const double tasbeehStateSlide = 12;
const double tasbeehDotPopStart = 0.35;
const double tasbeehDotPopPeak = 1.25;
const double tasbeehRingPulse = 1.04;
const double tasbeehNumberPulse = 1.08;
const double tasbeehPulseGlow = 0.10;
const double tasbeehChipIntervalSpan = 0.62;
