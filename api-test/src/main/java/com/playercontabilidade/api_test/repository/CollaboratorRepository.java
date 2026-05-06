package com.playercontabilidade.api_test.repository;

import com.playercontabilidade.api_test.domain.Collaborator;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CollaboratorRepository extends JpaRepository<Collaborator, Long> {

    boolean existsByEmailIgnoreCase(String email);

    Optional<Collaborator> findByEmailIgnoreCase(String email);
}
