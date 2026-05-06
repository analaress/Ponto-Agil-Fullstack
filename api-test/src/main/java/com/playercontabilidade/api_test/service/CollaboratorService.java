package com.playercontabilidade.api_test.service;

import com.playercontabilidade.api_test.domain.Collaborator;
import com.playercontabilidade.api_test.domain.CollaboratorRole;
import com.playercontabilidade.api_test.dto.CreateCollaboratorRequest;
import com.playercontabilidade.api_test.exception.BusinessException;
import com.playercontabilidade.api_test.repository.CollaboratorRepository;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class CollaboratorService {

    private static final Logger logger = LoggerFactory.getLogger(CollaboratorService.class);

    private final CollaboratorRepository collaboratorRepository;

    public CollaboratorService(CollaboratorRepository collaboratorRepository) {
        this.collaboratorRepository = collaboratorRepository;
    }

    @Transactional
    public Collaborator create(CreateCollaboratorRequest request) {
        String email = request.email().trim().toLowerCase();
        logger.info("Solicitacao de cadastro de colaborador recebida: email={}, perfil={}", email, request.role());

        if (collaboratorRepository.existsByEmailIgnoreCase(email)) {
            logger.warn("Cadastro de colaborador recusado: email={} ja existe", email);
            throw new BusinessException("Ja existe um colaborador com este e-mail.");
        }

        CollaboratorRole role = request.role() == null ? CollaboratorRole.COLABORADOR : request.role();
        Collaborator collaborator = new Collaborator(request.name().trim(), email, role);
        Collaborator saved = collaboratorRepository.save(collaborator);

        logger.info("Colaborador cadastrado: id={}, email={}, perfil={}", saved.getId(), saved.getEmail(), saved.getRole());
        return saved;
    }

    @Transactional(readOnly = true)
    public List<Collaborator> list() {
        List<Collaborator> collaborators = collaboratorRepository.findAll();
        logger.info("Consulta de colaboradores: total={}", collaborators.size());
        return collaborators;
    }
}
