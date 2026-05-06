package com.playercontabilidade.api_test.dto;

import com.playercontabilidade.api_test.domain.Collaborator;
import com.playercontabilidade.api_test.domain.CollaboratorRole;
import java.time.OffsetDateTime;

public record CollaboratorResponse(
        Long id,
        String name,
        String email,
        CollaboratorRole role,
        OffsetDateTime createdAt
) {
    public static CollaboratorResponse from(Collaborator collaborator) {
        return new CollaboratorResponse(
                collaborator.getId(),
                collaborator.getName(),
                collaborator.getEmail(),
                collaborator.getRole(),
                collaborator.getCreatedAt()
        );
    }
}
