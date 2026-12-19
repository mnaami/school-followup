package org.schoolfollowup.quran.api;

import java.time.Duration;
import java.util.EnumMap;
import java.util.Map;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.request.WebRequest;

@Tag(name = "quran")
@RestController
@RequestMapping("/api/v1/quran")
public class QuranController {

    private final Map<Riwaya, QuranStructureDto> dtos = new EnumMap<>(Riwaya.class);

    public QuranController(QuranReference reference) {
        for (Riwaya riwaya : Riwaya.values()) {
            dtos.put(riwaya, QuranStructureDto.from(reference.structure(riwaya), reference.dataVersion(riwaya)));
        }
    }

    @Operation(operationId = "getQuranStructure",
        summary = "Quran structure (surahs and division starts) for a riwaya")
    @ApiResponse(responseCode = "200", content = @Content(mediaType = MediaType.APPLICATION_JSON_VALUE,
        schema = @Schema(implementation = QuranStructureDto.class)))
    @ApiResponse(responseCode = "404", description = "Unknown riwaya",
        content = @Content(mediaType = MediaType.APPLICATION_PROBLEM_JSON_VALUE,
            schema = @Schema(implementation = ProblemDetail.class)))
    @GetMapping(value = "/{riwaya}/structure", produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<QuranStructureDto> structure(@PathVariable String riwaya, WebRequest request) {
        Riwaya parsed = Riwaya.parse(riwaya)
            .orElseThrow(() -> new NotFoundException("Unknown riwaya: " + riwaya));
        QuranStructureDto dto = dtos.get(parsed);
        String etag = "\"" + dto.dataVersion() + "\"";
        CacheControl cache = CacheControl.maxAge(Duration.ofDays(1)).cachePublic();
        if (request.checkNotModified(etag)) {
            return ResponseEntity.status(HttpStatus.NOT_MODIFIED).eTag(etag).cacheControl(cache).build();
        }
        return ResponseEntity.ok().eTag(etag).cacheControl(cache).body(dto);
    }
}
