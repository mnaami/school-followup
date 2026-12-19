package org.schoolfollowup.sessions.domain;

import org.schoolfollowup.tenancy.domain.InstitutionCreated;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

/** Runs synchronously inside the institution-creating transaction. */
@Component
class InstitutionCreatedListener {

    private final DefaultRatingScale defaultScale;

    InstitutionCreatedListener(DefaultRatingScale defaultScale) {
        this.defaultScale = defaultScale;
    }

    @EventListener
    void on(InstitutionCreated event) {
        defaultScale.createFor(event.institutionId());
    }
}
