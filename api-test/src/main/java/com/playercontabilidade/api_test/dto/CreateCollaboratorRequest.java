package com.playercontabilidade.api_test.dto;

import com.playercontabilidade.api_test.domain.CollaboratorRole;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record CreateCollaboratorRequest(
        @NotBlank @Size(max = 120) String name,
        @NotBlank @Email @Size(max = 160) String email,
        CollaboratorRole role
) {
}
