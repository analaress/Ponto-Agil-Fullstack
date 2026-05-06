package com.playercontabilidade.api_test.repository;

import com.playercontabilidade.api_test.domain.AuditEvent;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AuditEventRepository extends JpaRepository<AuditEvent, Long> {
}
