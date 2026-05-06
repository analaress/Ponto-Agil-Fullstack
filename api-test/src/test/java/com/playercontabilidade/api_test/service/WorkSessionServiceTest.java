package com.playercontabilidade.api_test.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.playercontabilidade.api_test.domain.ActivityType;
import com.playercontabilidade.api_test.domain.Collaborator;
import com.playercontabilidade.api_test.domain.CollaboratorRole;
import com.playercontabilidade.api_test.domain.WorkSession;
import com.playercontabilidade.api_test.domain.WorkSessionStatus;
import com.playercontabilidade.api_test.dto.CheckInRequest;
import com.playercontabilidade.api_test.dto.CheckOutRequest;
import com.playercontabilidade.api_test.dto.ReportResponse;
import com.playercontabilidade.api_test.exception.BusinessException;
import com.playercontabilidade.api_test.repository.CollaboratorRepository;
import com.playercontabilidade.api_test.repository.WorkSessionRepository;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
class WorkSessionServiceTest {

    private final WorkSessionService workSessionService;
    private final WorkSessionRepository workSessionRepository;
    private final CollaboratorRepository collaboratorRepository;

    @Autowired
    WorkSessionServiceTest(
            WorkSessionService workSessionService,
            WorkSessionRepository workSessionRepository,
            CollaboratorRepository collaboratorRepository
    ) {
        this.workSessionService = workSessionService;
        this.workSessionRepository = workSessionRepository;
        this.collaboratorRepository = collaboratorRepository;
    }

    @Test
    void checkInCreatesOpenSessionWithPlannedActivities() {
        Collaborator collaborator = collaborator("ana.checkin@example.com");

        WorkSession session = workSessionService.checkIn(new CheckInRequest(
                collaborator.getId(),
                List.of("Conferir ponto", "Gerar relatorio")
        ));

        assertThat(session.getStatus()).isEqualTo(WorkSessionStatus.EM_ANDAMENTO);
        assertThat(session.getEndedAt()).isNull();
        assertThat(session.getActivities())
                .hasSize(2)
                .allSatisfy(activity -> {
                    assertThat(activity.getType()).isEqualTo(ActivityType.PLANEJADA);
                    assertThat(activity.isCompleted()).isFalse();
                });
    }

    @Test
    void checkInRejectsCollaboratorWithOpenSession() {
        Collaborator collaborator = collaborator("ana.duplicada@example.com");
        CheckInRequest request = new CheckInRequest(collaborator.getId(), List.of("Planejar dia"));

        workSessionService.checkIn(request);

        assertThatThrownBy(() -> workSessionService.checkIn(request))
                .isInstanceOf(BusinessException.class)
                .hasMessage("Este colaborador ja possui uma jornada em andamento.");
    }

    @Test
    void checkOutClosesOpenSessionWithCompletedAndUnplannedActivities() {
        Collaborator collaborator = collaborator("ana.checkout@example.com");
        WorkSession session = workSessionService.checkIn(new CheckInRequest(
                collaborator.getId(),
                List.of("Atividade A", "Atividade B")
        ));
        workSessionRepository.flush();
        Long completedActivityId = session.getActivities().getFirst().getId();

        WorkSession closed = workSessionService.checkOut(session.getId(), new CheckOutRequest(
                List.of(completedActivityId),
                List.of("Atendimento emergencial")
        ));

        assertThat(closed.getStatus()).isEqualTo(WorkSessionStatus.ENCERRADA);
        assertThat(closed.getEndedAt()).isNotNull();
        assertThat(closed.getActivities())
                .filteredOn(activity -> activity.getType() == ActivityType.PLANEJADA && activity.isCompleted())
                .hasSize(1);
        assertThat(closed.getActivities())
                .filteredOn(activity -> activity.getType() == ActivityType.NAO_PLANEJADA && activity.isCompleted())
                .hasSize(1);
    }

    @Test
    void checkOutRejectsAlreadyClosedSession() {
        Collaborator collaborator = collaborator("ana.fechada@example.com");
        WorkSession session = workSessionService.checkIn(new CheckInRequest(
                collaborator.getId(),
                List.of("Atividade")
        ));

        workSessionService.checkOut(session.getId(), new CheckOutRequest(List.of(), List.of()));

        assertThatThrownBy(() -> workSessionService.checkOut(session.getId(), new CheckOutRequest(List.of(), List.of())))
                .isInstanceOf(BusinessException.class)
                .hasMessage("Esta jornada ja foi encerrada.");
    }

    @Test
    void reportReturnsZeroWhenThereAreNoSessions() {
        ReportResponse report = workSessionService.report();

        assertThat(report.totalWorkedHours()).isZero();
        assertThat(report.plannedActivities()).isZero();
        assertThat(report.completedActivities()).isZero();
        assertThat(report.unplannedActivities()).isZero();
        assertThat(report.adherencePercentage()).isZero();
    }

    @Test
    void reportCalculatesActivityTotalsAndAdherence() {
        Collaborator collaborator = collaborator("ana.relatorio@example.com");
        WorkSession session = workSessionService.checkIn(new CheckInRequest(
                collaborator.getId(),
                List.of("Atividade A", "Atividade B")
        ));
        workSessionRepository.flush();
        Long completedActivityId = session.getActivities().getFirst().getId();

        workSessionService.checkOut(session.getId(), new CheckOutRequest(
                List.of(completedActivityId),
                List.of("Atividade fora do planejamento")
        ));
        workSessionRepository.flush();

        ReportResponse report = workSessionService.report();

        assertThat(report.plannedActivities()).isEqualTo(2);
        assertThat(report.completedActivities()).isEqualTo(2);
        assertThat(report.unplannedActivities()).isEqualTo(1);
        assertThat(report.adherencePercentage()).isEqualByComparingTo("50.00");
    }

    private Collaborator collaborator(String email) {
        return collaboratorRepository.save(new Collaborator("Ana Teste", email, CollaboratorRole.COLABORADOR));
    }
}
