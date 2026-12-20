package org.schoolfollowup.notifications.domain;

import java.util.Map;
import java.util.UUID;

/** What goes to a user's devices: the stored title and body, and ids only in {@code data} (never notes). */
public record PushMessage(UUID userId, String title, String body, Map<String, String> data) {}
