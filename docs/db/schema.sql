-- =====================================================================
-- StarsOverMe(밤하늘 프로젝트) 물리 ERD 기반 MySQL 생성 스크립트
-- 대상: MySQL 8.0+ (MariaDB 10.6+ 호환) / InnoDB / utf8mb4
-- 작성자 : 박도영, 작성일 : 2026-12-19

CREATE DATABASE IF NOT EXISTS stars_over_me DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE stars_over_me;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `subscription_log`, `payment`, `subscription`, `billing_key`,
    `shooting_setting`, `post_hashtag`, `hashtag`, `post_like`, `post_report`, `post_photo`, `comment`, `post`,
    `chat_message`, `chat_room_member`, `chat_room`, `notification`, `follow`, `personal_map`,
    `refresh_token`, `favorite_spot`, `observation_spot`, `observation_index`, `light_pollution`,
    `weather_info`, `region`, `astro_event`, `mail_message`, `email_verification`, `user`;

SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------
-- 회원
-- ---------------------------------------------------------------------
CREATE TABLE `user` (
                        `user_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '회원 ID',
                        `email`	VARCHAR(100)	NOT NULL	COMMENT '이메일',
                        `password`	VARCHAR(255)	NOT NULL	COMMENT '비밀번호(암호화)',
                        `nickname`	VARCHAR(30)	NOT NULL	COMMENT '닉네임',
                        `customer_key`	VARCHAR(100)	NULL	COMMENT '토스 고객 식별 키(UUID, 첫 구독 시 생성)',
                        `role`	VARCHAR(20)	NOT NULL	DEFAULT 'FREE'	COMMENT '역할(FREE 무료회원/PREMIUM 유료회원/ADMIN 관리자)',
                        `status`	VARCHAR(20)	NOT NULL	DEFAULT 'ACTIVE'	COMMENT '상태(ACTIVE 정상/WITHDRAWN 탈퇴/SUSPENDED 관리자 정지)',
                        `suspend_reason`	VARCHAR(300)	NULL	COMMENT '정지 사유',
                        `is_activity_alarm`	TINYINT(1)	NOT NULL	DEFAULT 1	COMMENT '활동 알림 수신(댓글/좋아요/팔로우)',
                        `is_subscription_alarm`	TINYINT(1)	NOT NULL	DEFAULT 1	COMMENT '구독 알림 수신(결제/해지/만료)',
                        `is_spot_alarm`	TINYINT(1)	NOT NULL	DEFAULT 1	COMMENT '관심 관측지 알림 수신',
                        `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '가입일',
                        `withdrawn_at`	DATETIME	NULL	COMMENT '탈퇴일',
                        `profile_image_url` VARCHAR(500) NULL COMMENT '프로필 사진 URL',
                        CONSTRAINT `PK_USER` PRIMARY KEY (`user_id`),
                        CONSTRAINT `UK_USER_EMAIL` UNIQUE (`email`),
                        CONSTRAINT `UK_USER_CUSTOMER_KEY` UNIQUE (`customer_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='회원';

CREATE TABLE `refresh_token` (
                                 `token_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '토큰 ID',
                                 `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                                 `token_value`	VARCHAR(500)	NOT NULL	COMMENT '리프레시 토큰 값',
                                 `expires_at`	DATETIME	NOT NULL	COMMENT '만료 일시',
                                 `issued_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '발급 일시',
                                 CONSTRAINT `PK_REFRESH_TOKEN` PRIMARY KEY (`token_id`),
                                 INDEX `IDX_REFRESH_TOKEN_EXPIRES` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='리프레시토큰';

CREATE TABLE `email_verification` (
    `verification_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '이메일 인증 ID',
    `email`	VARCHAR(100)	NOT NULL	COMMENT '인증할 이메일(가입 전이라 회원 ID 없음)',
    `code`	VARCHAR(6)	NOT NULL	COMMENT '인증번호 6자리',
    `expires_at`	DATETIME	NOT NULL	COMMENT '만료 일시',
    `sent_at`	DATETIME	NOT NULL	COMMENT '발송 일시',
    `fail_count`	INT	NOT NULL	DEFAULT 0	COMMENT '인증번호 틀린 횟수',
    `is_verified`	TINYINT(1)	NOT NULL	DEFAULT 0	COMMENT '인증 완료 여부',
    CONSTRAINT `PK_EMAIL_VERIFICATION` PRIMARY KEY (`verification_id`),
    CONSTRAINT `UK_EMAIL_VERIFICATION_EMAIL` UNIQUE (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='이메일 인증';

CREATE TABLE `follow` (
                          `follow_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '팔로우 ID',
                          `from_user_id`	BIGINT	NOT NULL	COMMENT '회원 ID(대상)',
                          `to_user_id`	BIGINT	NOT NULL	COMMENT '회원 ID(요청자)',
                          `followed_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '팔로잉 날짜',
                          CONSTRAINT `PK_FOLLOW` PRIMARY KEY (`follow_id`),
                          CONSTRAINT `UK_FOLLOW_PAIR` UNIQUE (`from_user_id`, `to_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='팔로우중간테이블';

CREATE TABLE `personal_map` (
                                `map_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '개인 지도 ID',
                                `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                                `visibility`	VARCHAR(20)	NOT NULL	DEFAULT 'PUBLIC'	COMMENT '공개 범위(PUBLIC 전체/FOLLOWER 팔로우/PRIVATE 비공개)',
                                `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '생성일',
                                `updated_at`	DATETIME	NULL	COMMENT '수정일',
                                CONSTRAINT `PK_PERSONAL_MAP` PRIMARY KEY (`map_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='개인지도';

CREATE TABLE `notification` (
                                `notification_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '알림 번호',
                                `receiver_id`	BIGINT	NOT NULL	COMMENT '회원 ID(수신자)',
                                `sender_id`	BIGINT	NULL	COMMENT '회원 ID(보낸 사람, 시스템 알림은 NULL)',
                                `type`	VARCHAR(30)	NOT NULL	COMMENT '알림 타입(COMMENT/LIKE/FOLLOW/SUBSCRIPTION/SUBSCRIPTION_START/SUBSCRIPTION_CANCELED/SUBSCRIPTION_RENEW_SOON/SUBSCRIPTION_EXPIRE_SOON/SUBSCRIPTION_EXPIRED/SPOT/ASTRO/REPORT)',
                                `target_id`	BIGINT	NULL	COMMENT '대상 ID(type에 따라 게시글/결제/관측지 ID, 없으면 NULL)',
                                `is_read`	TINYINT(1)	NOT NULL	DEFAULT 0	COMMENT '알림 확인 여부',
                                `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '알림 생성일',
                                CONSTRAINT `PK_NOTIFICATION` PRIMARY KEY (`notification_id`),
                                INDEX `IDX_NOTIFICATION_RECEIVER` (`receiver_id`, `is_read`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='알림';

-- ---------------------------------------------------------------------
-- 메일
-- ---------------------------------------------------------------------
CREATE TABLE `mail_message` (
                                `mail_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '메일 번호',
                                `receiver_id`	BIGINT	NULL	COMMENT '회원 ID(수신자, 가입 전 인증 메일은 NULL)',
                                `mail_address`	VARCHAR(100)	NULL	COMMENT '받는 이메일 주소(가입 전 인증 메일만, 회원 메일은 NULL)',
                                `subject`	VARCHAR(255)	NOT NULL	COMMENT '메일 제목',
                                `content`	TEXT	NOT NULL	COMMENT '메일 본문',
                                `status`	VARCHAR(20)	NOT NULL	DEFAULT 'PENDING'	COMMENT '발송 상태(PENDING 대기/SENDING 발송중/SENT 완료/FAILED 실패)',
                                `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '생성일',
                                `try_count`	INT	NOT NULL	DEFAULT 0	COMMENT '재전송 횟수',
                                `last_try_at`	DATETIME	NULL	COMMENT '마지막 발송 시도 일시(NULL이면 재전송 대상에서 제외)',
                                CONSTRAINT `PK_MAIL_MESSAGE` PRIMARY KEY (`mail_id`),
                                INDEX `IDX_MAIL_MESSAGE_STATUS` (`status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='메일 발송 기록';

-- ---------------------------------------------------------------------
-- 채팅
-- ---------------------------------------------------------------------
CREATE TABLE `chat_room` (
                             `chat_room_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '채팅방 ID',
                             `last_message_at`	DATETIME	NULL	COMMENT '마지막 메시지 일시',
                             `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '생성일',
                             CONSTRAINT `PK_CHAT_ROOM` PRIMARY KEY (`chat_room_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='채팅방';

CREATE TABLE `chat_room_member` (
                                    `chat_room_member_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '채팅 ID',
                                    `chat_room_id`	BIGINT	NOT NULL	COMMENT '채팅방 ID',
                                    `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                                    CONSTRAINT `PK_CHAT_ROOM_MEMBER` PRIMARY KEY (`chat_room_member_id`),
                                    CONSTRAINT `UK_CHAT_ROOM_MEMBER` UNIQUE (`chat_room_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='채팅유저';

CREATE TABLE `chat_message` (
                                `chat_message_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '메시지 ID',
                                `chat_room_id`	BIGINT	NOT NULL	COMMENT '채팅방 ID',
                                `sender_id`	BIGINT	NOT NULL	COMMENT '회원 ID(보낸 사람)',
                                `content`	VARCHAR(1000)	NOT NULL	COMMENT '메시지 내용',
                                `is_read`	TINYINT(1)	NOT NULL	DEFAULT 0	COMMENT '읽음 여부',
                                `sent_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '전송 일시',
                                CONSTRAINT `PK_CHAT_MESSAGE` PRIMARY KEY (`chat_message_id`),
                                INDEX `IDX_CHAT_MESSAGE_ROOM_SENT` (`chat_room_id`, `sent_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='채팅메시지';

-- ---------------------------------------------------------------------
-- 지역 / 기상 / 관측
-- ---------------------------------------------------------------------
CREATE TABLE `region` (
                          `region_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '지역 ID',
                          `region_name`	VARCHAR(50)	NULL	COMMENT '지역명',
                          `grid_x`	INT	NOT NULL	COMMENT '기상청 격자 X',
                          `grid_y`	INT	NOT NULL	COMMENT '기상청 격자 Y',
                          `latitude`	DECIMAL(10, 7)	NOT NULL	COMMENT '대표 위도',
                          `longitude`	DECIMAL(10, 7)	NOT NULL	COMMENT '대표 경도',
                          CONSTRAINT `PK_REGION` PRIMARY KEY (`region_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='지역';

CREATE TABLE `weather_info` (
                                `weather_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '기상정보 ID',
                                `region_id`	BIGINT	NOT NULL	COMMENT '지역 ID',
                                `target_at`	DATETIME	NOT NULL	COMMENT '대상 일시(한국 시간, 정각)',
                                `cloud_cover`	INT	NULL	COMMENT '구름량(%) - Open-Meteo',
                                `precipitation_prob`	INT	NULL	COMMENT '강수확률(%) - 기상청',
                                `temperature`	DECIMAL(4, 1)	NULL	COMMENT '기온 - 기상청',
                                `humidity`	INT	NULL	COMMENT '습도 - 기상청',
                                `pm10`	INT	NULL	COMMENT '미세먼지 - 에어코리아',
                                `pm25`	INT	NULL	COMMENT '초미세먼지 - 에어코리아',
                                `moon_age`	DECIMAL(4, 1)	NULL	COMMENT '월령 - 한국천문연구원',
                                `moon_phase`	VARCHAR(20)	NULL	COMMENT '달 형상 - 한국천문연구원',
                                `moonrise`	TIME	NULL	COMMENT '월출 시각 - 한국천문연구원',
                                `moonset`	TIME	NULL	COMMENT '월몰 시각 - 한국천문연구원',
                                `collected_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '수집 일시',
                                CONSTRAINT `PK_WEATHER_INFO` PRIMARY KEY (`weather_id`),
                                CONSTRAINT `UK_WEATHER_INFO_REGION_TARGET` UNIQUE (`region_id`, `target_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='기상정보';

CREATE TABLE `observation_index` (
                                     `index_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '관측지수 ID',
                                     `region_id`	BIGINT	NOT NULL	COMMENT '지역 ID',
                                     `target_at`	DATETIME	NOT NULL	COMMENT '대상 일시',
                                     `score`	INT	NOT NULL	COMMENT '관측지수(0~100)',
                                     CONSTRAINT `PK_OBSERVATION_INDEX` PRIMARY KEY (`index_id`),
                                     CONSTRAINT `UK_OBSERVATION_INDEX_REGION_TARGET` UNIQUE (`region_id`, `target_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='관측지수';

CREATE TABLE `light_pollution` (
                                   `light_pollution_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '빛공해 ID',
                                   `region_id`	BIGINT	NOT NULL	COMMENT '지역 ID',
                                   `measurement_point`	VARCHAR(100)	NULL	COMMENT '측정 지점',
                                   `light_value`	DECIMAL(10, 3)	NOT NULL	COMMENT '빛공해 값',
                                   CONSTRAINT `PK_LIGHT_POLLUTION` PRIMARY KEY (`light_pollution_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='빛공해';

CREATE TABLE `observation_spot` (
                                    `spot_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '명소 ID',
                                    `region_id`	BIGINT	NOT NULL	COMMENT '지역 ID',
                                    `spot_name`	VARCHAR(100)	NOT NULL	COMMENT '명소명(TourAPI title)',
                                    `address`	VARCHAR(255)	NULL	COMMENT '주소(TourAPI addr1+addr2)',
                                    `latitude`	DECIMAL(10, 7)	NOT NULL	COMMENT '위도(TourAPI mapy)',
                                    `longitude`	DECIMAL(10, 7)	NOT NULL	COMMENT '경도(TourAPI mapx)',
                                    `description`	TEXT	NULL	COMMENT '소개(TourAPI overview)',
                                    `image_url`	VARCHAR(500)	NULL	COMMENT '대표 이미지 URL(TourAPI firstimage)',
                                    `source`	VARCHAR(20)	NOT NULL	DEFAULT 'TOUR_API'	COMMENT '출처(TOUR_API/USER)',
                                    `tour_content_id`	VARCHAR(50)	NULL	COMMENT 'TourAPI 콘텐츠 ID',
                                    `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '등록 일시',
                                    CONSTRAINT `PK_OBSERVATION_SPOT` PRIMARY KEY (`spot_id`),
                                    CONSTRAINT `UK_OBSERVATION_SPOT_TOUR_CONTENT` UNIQUE (`tour_content_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='관측명소';

CREATE TABLE `favorite_spot` (
                                 `favorite_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '관심관측지 ID',
                                 `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                                 `spot_id`	BIGINT	NOT NULL	COMMENT '명소 ID',
                                 `alert_score`	INT	NOT NULL	COMMENT '알림 기준 점수',
                                 `last_alerted_at`	DATETIME	NULL	COMMENT '마지막 알림 일시',
                                 `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '등록 일시',
                                 CONSTRAINT `PK_FAVORITE_SPOT` PRIMARY KEY (`favorite_id`),
                                 CONSTRAINT `UK_FAVORITE_SPOT_USER_SPOT` UNIQUE (`user_id`, `spot_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='관심관측지';

CREATE TABLE `astro_event` (
                               `event_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '천문현상 ID',
                               `event_name`	VARCHAR(100)	NOT NULL	COMMENT '천문현상명',
                               `occurred_at`	DATETIME	NOT NULL	COMMENT '발생 일시',
                               `description`	VARCHAR(500)	NULL	COMMENT '설명',
                               `is_monthly`	TINYINT(1)	NOT NULL	DEFAULT 0	COMMENT '월 요약 여부(1이면 발생 일시는 그 달 1일 0시)',
                               `collected_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '수집 일시',
                               CONSTRAINT `PK_ASTRO_EVENT` PRIMARY KEY (`event_id`),
                               INDEX `IDX_ASTRO_EVENT_OCCURRED` (`occurred_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='천문현상';

-- ---------------------------------------------------------------------
-- 게시글
-- ---------------------------------------------------------------------
CREATE TABLE `post` (
                        `post_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '게시글 번호',
                        `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID(작성자)',
                        `region_id`	BIGINT	NULL	COMMENT '지역 ID',
                        `title`	VARCHAR(100)	NOT NULL	COMMENT '제목',
                        `content`	TEXT	NOT NULL	COMMENT '내용',
                        `visibility`	VARCHAR(20)	NOT NULL	DEFAULT 'PUBLIC'	COMMENT '공개 범위(PUBLIC 전체/FOLLOWER 팔로우)',
                        `status`	VARCHAR(20)	NOT NULL	DEFAULT 'NORMAL'	COMMENT '게시글 상태(NORMAL 정상/DELETED 삭제/ADMIN_DELETED 관리자삭제)',
                        `shooting_location_address`	VARCHAR(255)	NULL	COMMENT '촬영 장소 주소',
                        `latitude`	DECIMAL(10, 7)	NULL	COMMENT '위도',
                        `longitude`	DECIMAL(10, 7)	NULL	COMMENT '경도',
                        `shooting_date`	DATETIME	NULL	COMMENT '촬영일',
                        `view_count`	INT	NOT NULL	DEFAULT 0	COMMENT '조회수',
                        `like_count`	INT	NOT NULL	DEFAULT 0	COMMENT '좋아요 수',
                        `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '작성일',
                        CONSTRAINT `PK_POST` PRIMARY KEY (`post_id`),
                        INDEX `IDX_POST_STATUS_CREATED` (`status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='게시글';

CREATE TABLE `shooting_setting` (
                                    `post_id`	BIGINT	NOT NULL	COMMENT '게시글 번호(PK, FK)',
                                    `camera`	VARCHAR(100)	NULL	COMMENT '카메라',
                                    `lens`	VARCHAR(100)	NULL	COMMENT '렌즈',
                                    `iso`	INT	NULL	COMMENT 'ISO',
                                    `aperture`	VARCHAR(20)	NULL	COMMENT '조리개',
                                    `shutter_speed`	VARCHAR(20)	NULL	COMMENT '노출시간',
                                    `focal_length`	VARCHAR(20)	NULL	COMMENT '초점거리',
                                    CONSTRAINT `PK_SHOOTING_SETTING` PRIMARY KEY (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='촬영설정';

CREATE TABLE `post_photo` (
                              `photo_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '사진 ID',
                              `post_id`	BIGINT	NOT NULL	COMMENT '게시글 번호',
                              `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID(촬영자)',
                              `file_path`	VARCHAR(500)	NOT NULL	COMMENT '사진 파일 위치',
                              `is_representative`	TINYINT(1)	NOT NULL	DEFAULT 0	COMMENT '대표사진 여부',
                              `is_map_visible`	TINYINT(1)	NOT NULL	DEFAULT 1	COMMENT '지도 내 사진 표시 여부',
                              `sido`	VARCHAR(30)	NULL	COMMENT '시·도',
                              `sigungu`	VARCHAR(30)	NULL	COMMENT '시·군·구',
                              CONSTRAINT `PK_POST_PHOTO` PRIMARY KEY (`photo_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='밤하늘 사진';

CREATE TABLE `comment` (
                           `comment_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '댓글 번호',
                           `post_id`	BIGINT	NOT NULL	COMMENT '게시글 번호',
                           `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID(작성자)',
                           `content`	VARCHAR(1000)	NOT NULL	COMMENT '내용',
                           `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '작성일',
                           CONSTRAINT `PK_COMMENT` PRIMARY KEY (`comment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='댓글';

CREATE TABLE `post_like` (
                             `like_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '좋아요 ID',
                             `post_id`	BIGINT	NOT NULL	COMMENT '게시글 번호',
                             `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                             `liked_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '좋아요 날짜',
                             CONSTRAINT `PK_POST_LIKE` PRIMARY KEY (`like_id`),
                             CONSTRAINT `UK_POST_LIKE_POST_USER` UNIQUE (`post_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='게시글좋아요';

CREATE TABLE `post_report` (
                               `report_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '신고 번호',
                               `post_id`	BIGINT	NOT NULL	COMMENT '게시글 번호',
                               `reporter_id`	BIGINT	NOT NULL	COMMENT '신고자 회원 ID',
                               `reason`	VARCHAR(300)	NOT NULL	COMMENT '신고 사유',
                               `status`	VARCHAR(20)	NOT NULL	DEFAULT 'PENDING'	COMMENT '처리 상태(PENDING 접수/IN_PROGRESS 처리중/DONE 완료)',
                               `reported_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '신고 날짜',
                               `processed_at`	DATETIME	NULL	COMMENT '처리 완료 날짜',
                               `message`	VARCHAR(300)	NULL	COMMENT '신고 안내 메시지',
                               `result`	VARCHAR(20)	NULL	COMMENT '처리 결과(DELETE 게시글 삭제/KEEP 게시글 유지)',
                               CONSTRAINT `PK_POST_REPORT` PRIMARY KEY (`report_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='신고';

CREATE TABLE `hashtag` (
                           `hashtag_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '해시태그 ID',
                           `tag_name`	VARCHAR(50)	NOT NULL	COMMENT '태그명',
                           CONSTRAINT `PK_HASHTAG` PRIMARY KEY (`hashtag_id`),
                           CONSTRAINT `UK_HASHTAG_TAG_NAME` UNIQUE (`tag_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='해시태그';

CREATE TABLE `post_hashtag` (
                                `post_hashtag_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '해시태그 중간 ID',
                                `post_id`	BIGINT	NOT NULL	COMMENT '게시글 번호',
                                `hashtag_id`	BIGINT	NOT NULL	COMMENT '해시태그 ID',
                                CONSTRAINT `PK_POST_HASHTAG` PRIMARY KEY (`post_hashtag_id`),
                                CONSTRAINT `UK_POST_HASHTAG_PAIR` UNIQUE (`post_id`, `hashtag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='해시태그중간테이블';

-- ---------------------------------------------------------------------
-- 구독 / 결제
-- ---------------------------------------------------------------------
CREATE TABLE `billing_key` (
                               `billing_key_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '빌링키 번호',
                               `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                               `customer_key`	VARCHAR(100)	NOT NULL	COMMENT '고객 식별 키(UUID)',
                               `billing_key`	VARCHAR(255)	NOT NULL	COMMENT '발급 자동결제 빌링키',
                               `card_company`	VARCHAR(50)	NULL	COMMENT '카드사명',
                               `masked_card_number`	VARCHAR(30)	NULL	COMMENT '마스킹된 카드번호',
                               `is_card_active`	TINYINT(1)	NOT NULL	DEFAULT 1	COMMENT '활성화 여부(해지/변경 시 0)',
                               `issued_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '발급 일시',
                               CONSTRAINT `PK_BILLING_KEY` PRIMARY KEY (`billing_key_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='빌링키 관리';

CREATE TABLE `subscription` (
                                `subscription_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '구독 번호',
                                `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                                `billing_key_id`	BIGINT	NOT NULL	COMMENT '연결된 빌링키 ID',
                                `plan_name`	VARCHAR(50)	NOT NULL	COMMENT '구독 플랜명',
                                `status`	VARCHAR(20)	NOT NULL	DEFAULT 'ACTIVE'	COMMENT '구독 상태(ACTIVE/EXPIRED)',
                                `is_auto_renewal`	TINYINT(1)	NOT NULL	DEFAULT 1	COMMENT '자동 갱신 여부',
                                `started_at`	DATETIME	NOT NULL	COMMENT '구독 시작 일시',
                                `expires_at`	DATETIME	NOT NULL	COMMENT '구독 만료 일시',
                                `auto_renew_canceled_at`	DATETIME	NULL	COMMENT '자동 갱신 해지 신청 일시',
                                `renewed_at`	DATETIME	NULL	COMMENT '자동 갱신 일시',
                                CONSTRAINT `PK_SUBSCRIPTION` PRIMARY KEY (`subscription_id`),
                                INDEX `IDX_SUBSCRIPTION_STATUS_EXPIRES` (`status`, `expires_at`)
    -- 1:1 확정 시: , CONSTRAINT `UK_SUBSCRIPTION_BILLING_KEY` UNIQUE (`billing_key_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='구독 상태 관리';

CREATE TABLE `payment` (
                           `payment_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '결제 번호',
                           `subscription_id`	BIGINT	NULL	COMMENT '구독 ID(첫 결제 실패 시 NULL)',
                           `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                           `order_id`	VARCHAR(64)	NOT NULL	COMMENT '주문번호(토스 결제 요청용)',
                           `payment_key`	VARCHAR(200)	NULL	COMMENT '토스 결제 키(승인 시 발급)',
                           `description`	VARCHAR(200)	NOT NULL	COMMENT '결제 내용',
                           `amount`	INT	NOT NULL	COMMENT '결제 금액',
                           `method`	VARCHAR(30)	NOT NULL	COMMENT '결제 방식',
                           `status`	VARCHAR(20)	NOT NULL	DEFAULT 'READY'	COMMENT '결제 상태(READY/DONE/FAILED)',
                           `fail_code`	VARCHAR(100)	NULL	COMMENT '결제 실패 코드',
                           `fail_message`	VARCHAR(500)	NULL	COMMENT '결제 실패 사유',
                           `is_auto_renewal`	TINYINT(1)	NOT NULL	DEFAULT 0	COMMENT '자동 갱신 결제 여부',
                           `requested_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '결제 요청 일시',
                           `paid_at`	DATETIME	NULL	COMMENT '결제 승인 일시(승인 전·실패 시 NULL)',
                           CONSTRAINT `PK_PAYMENT` PRIMARY KEY (`payment_id`),
                           CONSTRAINT `UK_PAYMENT_ORDER_ID` UNIQUE (`order_id`),
                           CONSTRAINT `UK_PAYMENT_PAYMENT_KEY` UNIQUE (`payment_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='결제내역';

CREATE TABLE `subscription_log` (
                                    `log_id`	BIGINT	NOT NULL	AUTO_INCREMENT	COMMENT '구독 이력 번호',
                                    `user_id`	BIGINT	NOT NULL	COMMENT '회원 ID',
                                    `subscription_id`	BIGINT	NOT NULL	COMMENT '구독 ID',
                                    `payment_id`	BIGINT	NULL	COMMENT '결제 번호(결제 이력일 때만)',
                                    `log_type`	VARCHAR(20)	NOT NULL	COMMENT '이력 유형(PAY/RENEW/CANCEL/RESUME/EXPIRE)',
                                    `detail`	VARCHAR(500)	NULL	COMMENT '이력 상세 내용',
                                    `created_at`	DATETIME	NOT NULL	DEFAULT CURRENT_TIMESTAMP	COMMENT '생성일',
                                    CONSTRAINT `PK_SUBSCRIPTION_LOG` PRIMARY KEY (`log_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='구독 변경 로그';

-- =====================================================================
-- FOREIGN KEY
-- =====================================================================
-- 회원 관련
ALTER TABLE `refresh_token` ADD CONSTRAINT `FK_user_TO_refresh_token` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `follow` ADD CONSTRAINT `FK_user_TO_follow_following` FOREIGN KEY (`to_user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `follow` ADD CONSTRAINT `FK_user_TO_follow_follower` FOREIGN KEY (`from_user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `personal_map` ADD CONSTRAINT `FK_user_TO_personal_map` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `notification` ADD CONSTRAINT `FK_user_TO_notification_receiver` FOREIGN KEY (`receiver_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `notification` ADD CONSTRAINT `FK_user_TO_notification_sender` FOREIGN KEY (`sender_id`) REFERENCES `user` (`user_id`) ON DELETE SET NULL;

-- 메일
ALTER TABLE `mail_message` ADD CONSTRAINT `FK_user_TO_mail_message` FOREIGN KEY (`receiver_id`) REFERENCES `user` (`user_id`);

-- 채팅
ALTER TABLE `chat_room_member` ADD CONSTRAINT `FK_chat_room_TO_chat_room_member` FOREIGN KEY (`chat_room_id`) REFERENCES `chat_room` (`chat_room_id`) ON DELETE CASCADE;
ALTER TABLE `chat_room_member` ADD CONSTRAINT `FK_user_TO_chat_room_member` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `chat_message` ADD CONSTRAINT `FK_chat_room_TO_chat_message` FOREIGN KEY (`chat_room_id`) REFERENCES `chat_room` (`chat_room_id`) ON DELETE CASCADE;
ALTER TABLE `chat_message` ADD CONSTRAINT `FK_user_TO_chat_message_sender` FOREIGN KEY (`sender_id`) REFERENCES `user` (`user_id`);

-- 지역 / 관측
ALTER TABLE `weather_info` ADD CONSTRAINT `FK_region_TO_weather_info` FOREIGN KEY (`region_id`) REFERENCES `region` (`region_id`);
ALTER TABLE `observation_index` ADD CONSTRAINT `FK_region_TO_observation_index` FOREIGN KEY (`region_id`) REFERENCES `region` (`region_id`);
ALTER TABLE `light_pollution` ADD CONSTRAINT `FK_region_TO_light_pollution` FOREIGN KEY (`region_id`) REFERENCES `region` (`region_id`);
ALTER TABLE `observation_spot` ADD CONSTRAINT `FK_region_TO_observation_spot` FOREIGN KEY (`region_id`) REFERENCES `region` (`region_id`);
ALTER TABLE `favorite_spot` ADD CONSTRAINT `FK_user_TO_favorite_spot` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `favorite_spot` ADD CONSTRAINT `FK_observation_spot_TO_favorite_spot` FOREIGN KEY (`spot_id`) REFERENCES `observation_spot` (`spot_id`);

-- 게시글
ALTER TABLE `post` ADD CONSTRAINT `FK_user_TO_post` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `post` ADD CONSTRAINT `FK_region_TO_post` FOREIGN KEY (`region_id`) REFERENCES `region` (`region_id`);
ALTER TABLE `shooting_setting` ADD CONSTRAINT `FK_post_TO_shooting_setting_1` FOREIGN KEY (`post_id`) REFERENCES `post` (`post_id`) ON DELETE CASCADE;
ALTER TABLE `post_photo` ADD CONSTRAINT `FK_post_TO_post_photo` FOREIGN KEY (`post_id`) REFERENCES `post` (`post_id`) ON DELETE CASCADE;
ALTER TABLE `post_photo` ADD CONSTRAINT `FK_user_TO_post_photo` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `comment` ADD CONSTRAINT `FK_post_TO_comment` FOREIGN KEY (`post_id`) REFERENCES `post` (`post_id`) ON DELETE CASCADE;
ALTER TABLE `comment` ADD CONSTRAINT `FK_user_TO_comment` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `post_like` ADD CONSTRAINT `FK_post_TO_post_like` FOREIGN KEY (`post_id`) REFERENCES `post` (`post_id`) ON DELETE CASCADE;
ALTER TABLE `post_like` ADD CONSTRAINT `FK_user_TO_post_like` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `post_report` ADD CONSTRAINT `FK_post_TO_post_report` FOREIGN KEY (`post_id`) REFERENCES `post` (`post_id`);
ALTER TABLE `post_report` ADD CONSTRAINT `FK_user_TO_post_report_reporter` FOREIGN KEY (`reporter_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `post_hashtag` ADD CONSTRAINT `FK_post_TO_post_hashtag` FOREIGN KEY (`post_id`) REFERENCES `post` (`post_id`) ON DELETE CASCADE;
ALTER TABLE `post_hashtag` ADD CONSTRAINT `FK_hashtag_TO_post_hashtag` FOREIGN KEY (`hashtag_id`) REFERENCES `hashtag` (`hashtag_id`);

-- 구독 / 결제
ALTER TABLE `billing_key` ADD CONSTRAINT `FK_user_TO_billing_key` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `subscription` ADD CONSTRAINT `FK_user_TO_subscription` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `subscription` ADD CONSTRAINT `FK_billing_key_TO_subscription` FOREIGN KEY (`billing_key_id`) REFERENCES `billing_key` (`billing_key_id`);
ALTER TABLE `payment` ADD CONSTRAINT `FK_subscription_TO_payment` FOREIGN KEY (`subscription_id`) REFERENCES `subscription` (`subscription_id`);
ALTER TABLE `payment` ADD CONSTRAINT `FK_user_TO_payment` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `subscription_log` ADD CONSTRAINT `FK_user_TO_subscription_log` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`);
ALTER TABLE `subscription_log` ADD CONSTRAINT `FK_subscription_TO_subscription_log` FOREIGN KEY (`subscription_id`) REFERENCES `subscription` (`subscription_id`);
ALTER TABLE `subscription_log` ADD CONSTRAINT `FK_payment_TO_subscription_log` FOREIGN KEY (`payment_id`) REFERENCES `payment` (`payment_id`);
