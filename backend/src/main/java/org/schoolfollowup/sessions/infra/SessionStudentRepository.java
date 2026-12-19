package org.schoolfollowup.sessions.infra;

import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.SessionStudent;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface SessionStudentRepository extends JpaRepository<SessionStudent, SessionStudent.Key> {

    List<SessionStudent> findBySessionId(UUID sessionId);

    @Query("select r.studentId from SessionStudent r where r.sessionId = :sid")
    List<UUID> studentIdsOf(@Param("sid") UUID sessionId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from SessionStudent r where r.sessionId = :sid")
    int deleteBySession(@Param("sid") UUID sessionId);
}
