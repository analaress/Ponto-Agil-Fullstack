package com.playercontabilidade.api_test.listener;

import static org.assertj.core.api.Assertions.assertThat;

import com.playercontabilidade.api_test.domain.AuditEvent;
import com.playercontabilidade.api_test.domain.Collaborator;
import com.playercontabilidade.api_test.domain.CollaboratorRole;
import com.playercontabilidade.api_test.domain.WorkSession;
import com.playercontabilidade.api_test.dto.CheckInRequest;
import com.playercontabilidade.api_test.dto.CheckOutRequest;
import com.playercontabilidade.api_test.repository.AuditEventRepository;
import com.playercontabilidade.api_test.repository.CollaboratorRepository;
import com.playercontabilidade.api_test.repository.WorkSessionRepository;
import com.playercontabilidade.api_test.service.WorkSessionService;
import java.util.List;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
@ActiveProfiles("test")
class WorkSessionAuditListenerTest {

    private final WorkSessionService workSessionService;
    private final WorkSessionRepository workSessionRepository;
    private final CollaboratorRepository collaboratorRepository;
    private final AuditEventRepository auditEventRepository;

    @Autowired
    WorkSessionAuditListenerTest(
            WorkSessionService workSessionService,
            WorkSessionRepository workSessionRepository,
            CollaboratorRepository collaboratorRepository,
            AuditEventRepository auditEventRepository
    ) {
        this.workSessionService = workSessionService;
        this.workSessionRepository = workSessionRepository;
        this.collaboratorRepository = collaboratorRepository;
        this.auditEventRepository = auditEventRepository;
    }

    @BeforeEach
    void cleanDatabase() {
        auditEventRepository.deleteAll();
        workSessionRepository.deleteAll();
        collaboratorRepository.deleteAll();
    }

    @AfterEach
    void cleanDatabaseAfterTest() {
        cleanDatabase();
    }

    @Test
    void recordsAuditEventsWhenSessionIsCheckedInAndCheckedOut() {
        Collaborator collaborator = collaboratorRepository.save(new Collaborator(
                "Ana Auditoria",
                "ana.auditoria@example.com",
                CollaboratorRole.COLABORADOR
        ));

        WorkSession session = workSessionService.checkIn(new CheckInRequest(
                collaborator.getId(),
                List.of("Conferir ponto")
        ));
        Long plannedActivityId = session.getActivities().getFirst().getId();

        workSessionService.checkOut(session.getId(), new CheckOutRequest(
                List.of(plannedActivityId),
                List.of("Atendimento emergencial")
        ));

        List<AuditEvent> events = auditEventRepository.findAll();

        assertThat(events)
                .extracting(AuditEvent::getEventType)
                .containsExactlyInAnyOrder("WORK_SESSION_CHECKED_IN", "WORK_SESSION_CHECKED_OUT");
        assertThat(events)
                .allSatisfy(event -> {
                    assertThat(event.getWorkSessionId()).isEqualTo(session.getId());
                    assertThat(event.getCollaboratorId()).isEqualTo(collaborator.getId());
                });
    }
}
