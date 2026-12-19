package org.schoolfollowup.support;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.schoolfollowup.common.infra.Mailer;

/** Test mailer: records every mail per recipient instead of sending. Thread-safe (ITs share it). */
public class CapturingMailer implements Mailer {

    public record Mail(String to, String subject, String body) {}

    private static final Pattern TOKEN = Pattern.compile("token=([A-Za-z0-9_-]+)");

    private final Map<String, List<Mail>> byRecipient = new ConcurrentHashMap<>();

    @Override
    public void send(String to, String subject, String textBody) {
        byRecipient.computeIfAbsent(to.toLowerCase(), k -> new CopyOnWriteArrayList<>())
            .add(new Mail(to, subject, textBody));
    }

    public Optional<Mail> lastTo(String email) {
        List<Mail> mails = byRecipient.get(email.trim().toLowerCase());
        return mails == null || mails.isEmpty() ? Optional.empty() : Optional.of(mails.get(mails.size() - 1));
    }

    public List<Mail> allTo(String email) {
        return List.copyOf(byRecipient.getOrDefault(email.trim().toLowerCase(), List.of()));
    }

    public static String extractToken(String body) {
        Matcher m = TOKEN.matcher(body);
        if (!m.find()) {
            throw new IllegalArgumentException("no token= link in mail body");
        }
        return m.group(1);
    }
}
