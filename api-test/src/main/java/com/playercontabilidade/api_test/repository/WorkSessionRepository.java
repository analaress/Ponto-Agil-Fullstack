package com.playercontabilidade.api_test.repository;

import com.playercontabilidade.api_test.domain.WorkSession;
import com.playercontabilidade.api_test.domain.WorkSessionStatus;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface WorkSessionRepository extends JpaRepository<WorkSession, Long> {

    boolean existsByCollaboratorIdAndStatus(Long collaboratorId, WorkSessionStatus status);

    @EntityGraph(attributePaths = {"collaborator", "activities"})
    @Query("select ws from WorkSession ws where ws.id = :id")
    Optional<WorkSession> findDetailedById(@Param("id") Long id);

    @EntityGraph(attributePaths = {"collaborator", "activities"})
    List<WorkSession> findByCollaboratorIdOrderByStartedAtDesc(Long collaboratorId);

    @EntityGraph(attributePaths = {"collaborator", "activities"})
    List<WorkSession> findAllByOrderByStartedAtDesc();
}
