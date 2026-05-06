package com.playercontabilidade.api_test.service;

import com.playercontabilidade.api_test.domain.Activity;
import com.playercontabilidade.api_test.domain.ActivityType;
import com.playercontabilidade.api_test.domain.Collaborator;
import com.playercontabilidade.api_test.domain.WorkSession;
import com.playercontabilidade.api_test.domain.WorkSessionStatus;
import com.playercontabilidade.api_test.dto.CheckInRequest;
import com.playercontabilidade.api_test.dto.CheckOutRequest;
import com.playercontabilidade.api_test.dto.ReportResponse;
import com.playercontabilidade.api_test.event.WorkSessionCheckedInEvent;
import com.playercontabilidade.api_test.event.WorkSessionCheckedOutEvent;
import com.playercontabilidade.api_test.exception.BusinessException;
import com.playercontabilidade.api_test.exception.ResourceNotFoundException;
import com.playercontabilidade.api_test.repository.CollaboratorRepository;
import com.playercontabilidade.api_test.repository.WorkSessionRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class WorkSessionService {

    private static final Logger logger = LoggerFactory.getLogger(WorkSessionService.class);

    private final WorkSessionRepository workSessionRepository;
    private final CollaboratorRepository collaboratorRepository;
    private final ApplicationEventPublisher eventPublisher;

    public WorkSessionService(
            WorkSessionRepository workSessionRepository,
            CollaboratorRepository collaboratorRepository,
            ApplicationEventPublisher eventPublisher
    ) {
        this.workSessionRepository = workSessionRepository;
        this.collaboratorRepository = collaboratorRepository;
        this.eventPublisher = eventPublisher;
    }

    @Transactional
    public WorkSession checkIn(CheckInRequest request) {
        logger.info(
                "Solicitacao de check-in recebida: colaboradorId={}, atividadesPlanejadas={}",
                request.collaboratorId(),
                request.plannedActivities().size()
        );

        Collaborator collaborator = collaboratorRepository.findById(request.collaboratorId())
                .orElseThrow(() -> new ResourceNotFoundException("Colaborador nao encontrado."));

        if (workSessionRepository.existsByCollaboratorIdAndStatus(collaborator.getId(), WorkSessionStatus.EM_ANDAMENTO)) {
            logger.warn("Check-in recusado: colaboradorId={} ja possui jornada em andamento", collaborator.getId());
            throw new BusinessException("Este colaborador ja possui uma jornada em andamento.");
        }

        List<String> plannedActivities = normalizeDescriptions(request.plannedActivities());
        if (plannedActivities.isEmpty()) {
            logger.warn("Check-in recusado: colaboradorId={} sem atividades planejadas validas", collaborator.getId());
            throw new BusinessException("Informe ao menos uma atividade planejada.");
        }

        WorkSession workSession = new WorkSession(collaborator);
        plannedActivities.forEach(workSession::addPlannedActivity);
        WorkSession saved = workSessionRepository.save(workSession);

        eventPublisher.publishEvent(new WorkSessionCheckedInEvent(
                saved.getId(),
                collaborator.getId(),
                plannedActivities.size()
        ));

        logger.info(
                "Jornada iniciada: jornadaId={}, colaboradorId={}, atividadesPlanejadas={}",
                saved.getId(),
                collaborator.getId(),
                plannedActivities.size()
        );

        return saved;
    }

    @Transactional
    public WorkSession checkOut(Long id, CheckOutRequest request) {
        logger.info(
                "Solicitacao de check-out recebida: jornadaId={}, planejadasConcluidas={}, naoPlanejadas={}",
                id,
                request.completedPlannedActivityIds().size(),
                request.unplannedActivities().size()
        );

        WorkSession workSession = workSessionRepository.findDetailedById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Jornada nao encontrada."));

        if (!workSession.isOpen()) {
            logger.warn("Check-out recusado: jornadaId={} ja esta encerrada", id);
            throw new BusinessException("Esta jornada ja foi encerrada.");
        }

        Set<Long> completedIds = new HashSet<>(request.completedPlannedActivityIds());
        for (Long activityId : completedIds) {
            Activity activity = findPlannedActivity(workSession, activityId);
            activity.complete();
        }

        List<String> unplannedActivities = normalizeDescriptions(request.unplannedActivities());
        unplannedActivities.forEach(workSession::addUnplannedActivity);
        workSession.close(OffsetDateTime.now());

        eventPublisher.publishEvent(new WorkSessionCheckedOutEvent(
                workSession.getId(),
                workSession.getCollaborator().getId(),
                completedIds.size(),
                unplannedActivities.size()
        ));

        logger.info(
                "Jornada encerrada: jornadaId={}, colaboradorId={}, planejadasConcluidas={}, naoPlanejadas={}",
                workSession.getId(),
                workSession.getCollaborator().getId(),
                completedIds.size(),
                unplannedActivities.size()
        );

        return workSession;
    }

    @Transactional(readOnly = true)
    public List<WorkSession> list(Long collaboratorId) {
        if (collaboratorId != null) {
            List<WorkSession> sessions = workSessionRepository.findByCollaboratorIdOrderByStartedAtDesc(collaboratorId);
            logger.info("Consulta de jornadas por colaborador: colaboradorId={}, total={}", collaboratorId, sessions.size());
            return sessions;
        }

        List<WorkSession> sessions = workSessionRepository.findAllByOrderByStartedAtDesc();
        logger.info("Consulta de jornadas geral: total={}", sessions.size());
        return sessions;
    }

    @Transactional(readOnly = true)
    public ReportResponse report() {
        List<WorkSession> sessions = workSessionRepository.findAllByOrderByStartedAtDesc();

        BigDecimal totalHours = sessions.stream()
                .filter(session -> session.getEndedAt() != null)
                .map(this::workedHours)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        long planned = sessions.stream()
                .flatMap(session -> session.getActivities().stream())
                .filter(activity -> activity.getType() == ActivityType.PLANEJADA)
                .count();

        long completed = sessions.stream()
                .flatMap(session -> session.getActivities().stream())
                .filter(Activity::isCompleted)
                .count();

        long completedPlanned = sessions.stream()
                .flatMap(session -> session.getActivities().stream())
                .filter(activity -> activity.getType() == ActivityType.PLANEJADA)
                .filter(Activity::isCompleted)
                .count();

        long unplanned = sessions.stream()
                .flatMap(session -> session.getActivities().stream())
                .filter(activity -> activity.getType() == ActivityType.NAO_PLANEJADA)
                .count();

        BigDecimal adherence = planned == 0
                ? BigDecimal.ZERO
                : BigDecimal.valueOf(completedPlanned)
                        .multiply(BigDecimal.valueOf(100))
                        .divide(BigDecimal.valueOf(planned), 2, RoundingMode.HALF_UP);

        ReportResponse response = new ReportResponse(
                totalHours.setScale(2, RoundingMode.HALF_UP),
                planned,
                completed,
                unplanned,
                adherence
        );

        logger.info(
                "Relatorio consolidado calculado: jornadas={}, horas={}, planejadas={}, concluidas={}, naoPlanejadas={}, aderencia={}",
                sessions.size(),
                response.totalWorkedHours(),
                response.plannedActivities(),
                response.completedActivities(),
                response.unplannedActivities(),
                response.adherencePercentage()
        );

        return response;
    }

    private Activity findPlannedActivity(WorkSession workSession, Long activityId) {
        return workSession.getActivities().stream()
                .filter(activity -> activity.getType() == ActivityType.PLANEJADA)
                .filter(activity -> activity.getId().equals(activityId))
                .findFirst()
                .orElseThrow(() -> new BusinessException("Atividade planejada invalida para esta jornada."));
    }

    private List<String> normalizeDescriptions(List<String> descriptions) {
        return descriptions.stream()
                .map(String::trim)
                .filter(description -> !description.isBlank())
                .distinct()
                .toList();
    }

    private BigDecimal workedHours(WorkSession session) {
        long minutes = Duration.between(session.getStartedAt(), session.getEndedAt()).toMinutes();
        return BigDecimal.valueOf(minutes).divide(BigDecimal.valueOf(60), 2, RoundingMode.HALF_UP);
    }
}
