package org.schoolfollowup.schedule.infra;

import java.util.Collection;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.schedule.domain.ClassSlot;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ClassSlotRepository extends JpaRepository<ClassSlot, UUID> {

    List<ClassSlot> findByClassIdIn(Collection<UUID> classIds);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from ClassSlot s where s.classId = :classId")
    void deleteAllByClassId(@Param("classId") UUID classId);
}
