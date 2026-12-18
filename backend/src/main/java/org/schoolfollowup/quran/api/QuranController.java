package org.schoolfollowup.quran.api;

import java.time.Duration;
import java.util.EnumMap;
import java.util.Map;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/quran")
public class QuranController {

    private final Map<Riwaya, QuranStructureDto> dtos = new EnumMap<>(Riwaya.class);

    public QuranController(QuranReference reference) {
        for (Riwaya riwaya : Riwaya.values()) {
            dtos.put(riwaya, QuranStructureDto.from(reference.structure(riwaya)));
        }
    }

    @GetMapping("/{riwaya}/structure")
    public ResponseEntity<QuranStructureDto> structure(@PathVariable String riwaya) {
        Riwaya parsed = Riwaya.parse(riwaya)
            .orElseThrow(() -> new NotFoundException("Unknown riwaya: " + riwaya));
        return ResponseEntity.ok()
            .cacheControl(CacheControl.maxAge(Duration.ofDays(1)).cachePublic())
            .body(dtos.get(parsed));
    }
}
