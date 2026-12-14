package com.agstech.rent.repository;

import com.agstech.rent.model.Session;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.OffsetDateTime;
import java.util.Optional;

public interface SessionRepository extends JpaRepository<Session, String> {
    void deleteByExpiresAtBefore(OffsetDateTime now);
}
