-- ============================================================
-- Automation Test Task – MySQL Database Schema
-- Telegram ⇄ ElevenLabs Voice Agents Manager
-- ============================================================

CREATE DATABASE IF NOT EXISTS automation_test_task
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE automation_test_task;

-- -----------------------------------------------------------
-- 1. Telegram users
-- -----------------------------------------------------------
CREATE TABLE telegram_users (
    id              INT             AUTO_INCREMENT  PRIMARY KEY,
    telegram_id     BIGINT          NOT NULL        UNIQUE,
    username        VARCHAR(255)    NULL,
    first_name      VARCHAR(255)    NULL,
    last_name       VARCHAR(255)    NULL,
    created_at      TIMESTAMP       NOT NULL        DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL        DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_telegram_id (telegram_id)
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- 2. ElevenLabs voice agents (linked to a telegram user)
-- -----------------------------------------------------------
CREATE TABLE elevenlabs_agents (
    id              INT             AUTO_INCREMENT  PRIMARY KEY,
    user_id         INT             NOT NULL,
    agent_id        VARCHAR(255)    NOT NULL,                       -- ElevenLabs agent UUID
    agent_name      VARCHAR(255)    NULL,
    prompt          TEXT            NULL,
    welcome_message TEXT            NULL,                           -- first_message in ElevenLabs terms
    created_at      TIMESTAMP       NOT NULL        DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL        DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_agent_user
        FOREIGN KEY (user_id) REFERENCES telegram_users(id)
        ON DELETE CASCADE,

    INDEX idx_agent_user (user_id),
    INDEX idx_agent_id   (agent_id)
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- 3. Agent knowledge-base documents
-- -----------------------------------------------------------
CREATE TABLE agent_knowledge (
    id              INT             AUTO_INCREMENT  PRIMARY KEY,
    agent_id        INT             NOT NULL,                       -- FK → elevenlabs_agents.id
    title           VARCHAR(255)    NULL,
    content         TEXT            NOT NULL,
    created_at      TIMESTAMP       NOT NULL        DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL        DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_knowledge_agent
        FOREIGN KEY (agent_id) REFERENCES elevenlabs_agents(id)
        ON DELETE CASCADE,

    INDEX idx_knowledge_agent (agent_id)
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- 4. User sessions (currently selected agent per user)
-- -----------------------------------------------------------
CREATE TABLE user_sessions (
    id                  INT             AUTO_INCREMENT  PRIMARY KEY,
    user_id             INT             NOT NULL        UNIQUE,
    active_agent_id     VARCHAR(255)    NULL,                       -- ElevenLabs agent UUID
    active_db_agent_id  INT             NULL,                       -- elevenlabs_agents.id (for JOINs)
    updated_at          TIMESTAMP       NOT NULL        DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_session_user
        FOREIGN KEY (user_id) REFERENCES telegram_users(id)
        ON DELETE CASCADE,

    INDEX idx_session_user (user_id)
) ENGINE=InnoDB;
