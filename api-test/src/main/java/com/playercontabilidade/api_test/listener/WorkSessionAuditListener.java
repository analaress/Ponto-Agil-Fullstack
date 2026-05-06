package com.playercontabilidade.api_test.listener;

import com.playercontabilidade.api_test.domain.AuditEvent;
import com.playercontabilidade.api_test.event.WorkSessionCheckedInEvent;
import com.playercontabilidade.api_test.event.WorkSessionCheckedOutEvent;
import com.playercontabilidade.api_test.repository.AuditEventRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.event.TransactionalEventListener;

@Component
public class WorkSessionAuditListener {

    private static final Logger logger = LoggerFactory.getLogger(WorkSessionAuditListener.class);

    private final AuditEventRepository auditEventRepository;

    public WorkSessionAuditListener(AuditEventRepository auditEventRepository) {
        this.auditEventRepository = auditEventRepository;
    }

    @TransactionalEventListener
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onCheckIn(WorkSessionCheckedInEvent event) {
        auditEventRepository.save(new AuditEvent(
                "WORK_SESSION_CHECKED_IN",
                event.workSessionId(),
                event.collaboratorId(),
                "Jornada iniciada com " + event.plannedActivities() + " atividades planejadas."
        ));
        logger.info(
                "Auditoria registrada: tipo=WORK_SESSION_CHECKED_IN, jornadaId={}, colaboradorId={}",
                event.workSessionId(),
                event.collaboratorId()
        );
    }

    @TransactionalEventListener
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onCheckOut(WorkSessionCheckedOutEvent event) {
        auditEventRepository.save(new AuditEvent(
                "WORK_SESSION_CHECKED_OUT",
                event.workSessionId(),
                event.collaboratorId(),
                "Jornada encerrada com " + event.completedPlannedActivities()
                        + " planejadas concluidas e " + event.unplannedActivities()
                        + " atividades nao planejadas."
        ));
        logger.info(
                "Auditoria registrada: tipo=WORK_SESSION_CHECKED_OUT, jornadaId={}, colaboradorId={}",
                event.workSessionId(),
                event.collaboratorId()
        );
    }
}
