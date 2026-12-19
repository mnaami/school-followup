package org.schoolfollowup.common.infra;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

@Component
public class SmtpMailer implements Mailer {

    private static final Logger log = LoggerFactory.getLogger(SmtpMailer.class);
    private static final String FROM = "no-reply@school-followup.local";

    private final JavaMailSender sender;

    public SmtpMailer(JavaMailSender sender) {
        this.sender = sender;
    }

    /** A failure is logged (never with the body, which carries a token) and swallowed: the user can ask again. */
    @Override
    public void send(String to, String subject, String textBody) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setFrom(FROM);
            message.setTo(to);
            message.setSubject(subject);
            message.setText(textBody);
            sender.send(message);
        } catch (RuntimeException e) {
            log.warn("Failed to send email ({}): {}", e.getClass().getSimpleName(), e.getMessage());
        }
    }
}
