package org.schoolfollowup.schedule.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.schedule.domain.Prayer;
import org.schoolfollowup.schedule.domain.PrayerSettings;
import org.schoolfollowup.schedule.domain.PrayerSettingsService;
import org.schoolfollowup.schedule.domain.Wilayas;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "schedule")
@RestController
public class PrayerSettingsController {

    public record WilayaDto(String code, String nameAr, String nameLatin) {}

    public record PrayerSettingsRequest(
        @Nullable @Schema(description = "Wilaya code \"01\"..\"69\"; null clears it") String wilaya,
        // Required in the contract (the repo marks every non-@Nullable record component required, and a
        // nullable map generates a broken Dart type); the server still accepts a body without it (all zeros).
        @Schema(description = "Minutes -15..15 per FAJR, DHUHR, ASR, MAGHRIB, ISHA; a missing key is 0")
        Map<String, Integer> corrections) {}

    public record PrayerSettingsResponse(@Nullable String wilaya,
                                         @Schema(description = "All five prayers, minutes -15..15") Map<String, Integer> corrections) {
        static PrayerSettingsResponse from(PrayerSettings s) {
            Map<String, Integer> c = new LinkedHashMap<>();
            for (Prayer p : Prayer.values()) {
                c.put(p.name(), s.correction(p));
            }
            return new PrayerSettingsResponse(s.wilaya(), c);
        }
    }

    private final PrayerSettingsService service;
    private final TenantAccess access;
    private final List<WilayaDto> wilayas;

    public PrayerSettingsController(PrayerSettingsService service, TenantAccess access) {
        this.service = service;
        this.access = access;
        // Reading the list here makes a broken wilayas.csv stop the application at startup.
        this.wilayas = Wilayas.all().stream().map(w -> new WilayaDto(w.code(), w.nameAr(), w.nameLatin())).toList();
    }

    @Operation(operationId = "listWilayas")
    @GetMapping("/api/v1/wilayas")
    public List<WilayaDto> wilayas() {
        return wilayas;
    }

    @Operation(operationId = "getPrayerSettings")
    @GetMapping("/api/v1/institutions/{iid}/prayer-settings")
    public PrayerSettingsResponse get(@PathVariable UUID iid) {
        access.member(iid);
        return PrayerSettingsResponse.from(service.get(iid));
    }

    @Operation(operationId = "updatePrayerSettings")
    @PutMapping("/api/v1/institutions/{iid}/prayer-settings")
    public PrayerSettingsResponse update(@PathVariable UUID iid, @RequestBody PrayerSettingsRequest body) {
        access.admin(iid);
        return PrayerSettingsResponse.from(service.replace(iid, body.wilaya(), body.corrections()));
    }
}
