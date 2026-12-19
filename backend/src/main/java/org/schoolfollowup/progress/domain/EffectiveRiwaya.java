package org.schoolfollowup.progress.domain;

import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.tenancy.domain.Institution;

/** The one rule for a student's riwaya: their own, else the institution's default, else Warsh. */
public final class EffectiveRiwaya {

    private EffectiveRiwaya() {}

    public static Riwaya of(Institution inst, Student s) {
        Riwaya fallback = Riwaya.parse(inst.getDefaultRiwaya()).orElse(Riwaya.WARSH);
        return Riwaya.parse(s.getRiwaya()).orElse(fallback);
    }
}
