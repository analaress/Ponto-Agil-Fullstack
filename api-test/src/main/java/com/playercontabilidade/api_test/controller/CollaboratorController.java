package com.playercontabilidade.api_test.controller;

import com.playercontabilidade.api_test.dto.CollaboratorResponse;
import com.playercontabilidade.api_test.dto.CreateCollaboratorRequest;
import com.playercontabilidade.api_test.service.CollaboratorService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/colaboradores")
public class CollaboratorController {

    private final CollaboratorService collaboratorService;

    public CollaboratorController(CollaboratorService collaboratorService) {
        this.collaboratorService = collaboratorService;
    }

    @PostMapping
    public ResponseEntity<CollaboratorResponse> create(@Valid @RequestBody CreateCollaboratorRequest request) {
        CollaboratorResponse response = CollaboratorResponse.from(collaboratorService.create(request));
        return ResponseEntity.created(URI.create("/colaboradores/" + response.id())).body(response);
    }

    @GetMapping
    public List<CollaboratorResponse> list() {
        return collaboratorService.list().stream().map(CollaboratorResponse::from).toList();
    }
}
