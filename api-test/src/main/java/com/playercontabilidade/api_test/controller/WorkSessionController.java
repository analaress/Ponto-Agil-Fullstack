package com.playercontabilidade.api_test.controller;

import com.playercontabilidade.api_test.dto.CheckInRequest;
import com.playercontabilidade.api_test.dto.CheckOutRequest;
import com.playercontabilidade.api_test.dto.ReportResponse;
import com.playercontabilidade.api_test.dto.WorkSessionResponse;
import com.playercontabilidade.api_test.service.WorkSessionService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping
public class WorkSessionController {

    private final WorkSessionService workSessionService;

    public WorkSessionController(WorkSessionService workSessionService) {
        this.workSessionService = workSessionService;
    }

    @PostMapping("/jornadas/check-in")
    public ResponseEntity<WorkSessionResponse> checkIn(@Valid @RequestBody CheckInRequest request) {
        WorkSessionResponse response = WorkSessionResponse.from(workSessionService.checkIn(request));
        return ResponseEntity.created(URI.create("/jornadas/" + response.id())).body(response);
    }

    @PostMapping("/jornadas/{id}/check-out")
    public WorkSessionResponse checkOut(@PathVariable Long id, @Valid @RequestBody CheckOutRequest request) {
        return WorkSessionResponse.from(workSessionService.checkOut(id, request));
    }

    @GetMapping("/jornadas")
    public List<WorkSessionResponse> list(@RequestParam(required = false) Long collaboratorId) {
        return workSessionService.list(collaboratorId).stream().map(WorkSessionResponse::from).toList();
    }

    @GetMapping("/relatorios/consolidado")
    public ReportResponse report() {
        return workSessionService.report();
    }
}
