package org.schoolfollowup.notifications.domain;

/** macOS tokens are kept, but macOS gets in-app notifications only (no push). */
public enum DevicePlatform {
    ANDROID,
    WEB,
    MACOS
}
