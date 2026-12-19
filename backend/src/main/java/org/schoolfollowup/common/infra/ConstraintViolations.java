package org.schoolfollowup.common.infra;

import org.hibernate.exception.ConstraintViolationException;

/** Tells which database constraint a write broke, so only the expected one is mapped to a client error. */
public final class ConstraintViolations {

    private ConstraintViolations() {}

    /** True if Hibernate reports {@code constraintName} anywhere in the cause chain of {@code e}. */
    public static boolean violates(Throwable e, String constraintName) {
        for (Throwable t = e; t != null; t = t.getCause() == t ? null : t.getCause()) {
            if (t instanceof ConstraintViolationException cv && constraintName.equals(cv.getConstraintName())) {
                return true;
            }
        }
        return false;
    }
}
