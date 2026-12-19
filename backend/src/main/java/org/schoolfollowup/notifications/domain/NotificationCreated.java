package org.schoolfollowup.notifications.domain;

import java.util.List;
import java.util.UUID;

/**
 * Published after the notification rows commit, outside any transaction (listen with a plain
 * {@code @EventListener}). Only rows that were actually inserted are listed; a re-save lists none and is not
 * published.
 */
public record NotificationCreated(List<UUID> notificationIds) {}
