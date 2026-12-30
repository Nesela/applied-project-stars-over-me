-- 사진 게시글 더미데이터 추가 (기존 데이터를 삭제하지 않음)
-- 실행 순서: dummy_data.sql 실행 후 이 파일 실행. 다시 실행해도 중복 저장되지 않음
-- 사진 파일은 Git에 없음: 전달받은 dummy_photos.zip을 프로젝트 루트(pom.xml 위치)에 압축 해제
-- 좌표는 장소의 대표 위치이며 실제 촬영 지점과 다를 수 있음. 촬영 일시와 본문은 테스트용 임의 값

USE stars_over_me;
SET NAMES utf8mb4;
START TRANSACTION;

SET @user_id = (SELECT user_id FROM `user` WHERE email = 'starlog@test.com');
 
-- 1. 새별오름 나홀로나무
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 10, '새별오름 나홀로나무', '오름 능선과 외로운 나무 위로 펼쳐진 별하늘.', 'PUBLIC', 'NORMAL', '제주특별자치도 제주시 한림읍 금악리 산30-8',
       33.3674087, 126.3552528, '2026-09-05 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/saebyeol_oreum_tree.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/saebyeol_oreum_tree.jpg', 1, 1, '제주특별자치도', '제주시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 2. 1100고지 사슴상과 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 10, '1100고지 사슴상과 은하수', '1100고지 휴게소에서 담은 은하수.', 'PUBLIC', 'NORMAL', '제주특별자치도 서귀포시 1100로 1555',
       33.3576425, 126.4630027, '2026-09-12 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/jeju_1100_highland.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/jeju_1100_highland.jpg', 1, 1, '제주특별자치도', '서귀포시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 3. 가덕도 바닷마을 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 9, '가덕도 바닷마을 은하수', '마을 불빛과 함께 담은 은하수.', 'PUBLIC', 'NORMAL', '부산광역시 강서구 천성동',
       35.0229261, 128.8169189, '2026-08-20 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/busan_gadeokdo.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/busan_gadeokdo.jpg', 1, 1, '부산광역시', '강서구'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 4. 영양 국제밤하늘보호공원
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 4, '영양 국제밤하늘보호공원', '보호공원 입구에서 본 은하수.', 'PUBLIC', 'NORMAL', '경상북도 영양군 수비면 반딧불이로 227',
       36.8376446, 129.2714492, '2026-08-14 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/yeongyang_darksky_park.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/yeongyang_darksky_park.jpg', 1, 1, '경상북도', '영양군'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 5. 영양 밤하늘공원 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 4, '영양 밤하늘공원 은하수', '조형물 위로 흐르는 은하수.', 'PUBLIC', 'NORMAL', '경상북도 영양군 수비면 반딧불이로 227',
       36.8376446, 129.2714492, '2026-08-15 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/yeongyang_sky_tower.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/yeongyang_sky_tower.jpg', 1, 1, '경상북도', '영양군'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 6. 영양의 별궤적
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 4, '영양의 별궤적', '산골 마을 위에 남긴 별궤적.', 'PUBLIC', 'NORMAL', '경상북도 영양군 수비면',
       36.8376446, 129.2714492, '2026-10-03 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/yeongyang_star_trail.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/yeongyang_star_trail.jpg', 1, 1, '경상북도', '영양군'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 7. 전주 치명자산 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 7, '전주 치명자산 은하수', '산 위로 아치를 그린 은하수.', 'PUBLIC', 'NORMAL', '전북특별자치도 전주시 완산구 바람쐬는길 120',
       35.8032200, 127.1676097, '2026-07-18 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/jeonju_chimyeongjasan.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/jeonju_chimyeongjasan.jpg', 1, 1, '전북특별자치도', '전주시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 8. 합천 황매산 유성우
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 8, '합천 황매산 유성우', '정자 위로 쏟아지는 유성.', 'PUBLIC', 'NORMAL', '경상남도 합천군 가회면 황매산공원길 331',
       35.4822400, 127.9830805, '2026-08-12 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/hapcheon_hwangmaesan.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/hapcheon_hwangmaesan.jpg', 1, 1, '경상남도', '합천군'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 9. 청주 상당산성 별궤적
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 6, '청주 상당산성 별궤적', '성문 위로 돌아가는 별들.', 'PUBLIC', 'NORMAL', '충청북도 청주시 상당구 성내로 70',
       36.6618973, 127.5384372, '2026-10-10 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/cheongju_sangdang.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/cheongju_sangdang.jpg', 1, 1, '충청북도', '청주시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 10. 충주고구려천문과학관의 밤
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 6, '충주고구려천문과학관의 밤', '과학관에서 본 푸른 밤하늘.', 'PUBLIC', 'NORMAL', '충청북도 충주시 중앙탑면 묘곡내동길 100',
       37.0402656, 127.8483856, '2026-10-17 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/chungju_goguryeo.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/chungju_goguryeo.jpg', 1, 1, '충청북도', '충주시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 11. 대전 연수원 은하수 (확인 필요: 대전 중심 임시 좌표)
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 5, '대전 연수원 은하수', '돔 위로 떠오른 은하수.', 'PUBLIC', 'NORMAL', '대전광역시',
       36.3504000, 127.3845000, '2026-06-21 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/daejeon_training_center.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/daejeon_training_center.jpg', 1, 1, '대전광역시', NULL
FROM DUAL WHERE @post_id IS NOT NULL;

-- 12. 대전 성치산 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 5, '대전 성치산 은하수', '성치산에서 바라본 은하수.', 'PUBLIC', 'NORMAL', '대전광역시 동구 직동',
       36.4179000, 127.4798000, '2026-07-25 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/daejeon_seongchisan.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/daejeon_seongchisan.jpg', 1, 1, '대전광역시', '동구'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 13. 태백 함백산 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 3, '태백 함백산 은하수', '함백산 능선에서 본 은하수와 유성.', 'PUBLIC', 'NORMAL', '강원특별자치도 태백시',
       37.1611410, 128.9175420, '2026-08-11 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/taebaek_hambaeksan.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/taebaek_hambaeksan.jpg', 1, 1, '강원특별자치도', '태백시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 14. 강릉 안반데기 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 3, '강릉 안반데기 은하수', '안반데기에서 세로로 담은 은하수.', 'PUBLIC', 'NORMAL', '강원특별자치도 강릉시 왕산면 대기리 2214-98',
       37.6261106, 128.7407393, '2026-07-11 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/gangneung_anbandegi.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/gangneung_anbandegi.jpg', 1, 1, '강원특별자치도', '강릉시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 15. 북악 팔각정 별궤적
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 1, '북악 팔각정 별궤적', '팔각정 위로 흐르는 별.', 'PUBLIC', 'NORMAL', '서울특별시 종로구 북악산로 267',
       37.6020279, 126.9805643, '2026-11-07 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/seoul_bugak_palgakjeong.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/seoul_bugak_palgakjeong.jpg', 1, 1, '서울특별시', '종로구'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 16. 춘천 승호대 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 2, '춘천 승호대 은하수', '소양호 위로 펼쳐진 은하수.', 'PUBLIC', 'NORMAL', '강원특별자치도 춘천시 북산면 부귀리 산59-8',
       37.9554742, 127.8621599, '2026-05-23 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/chuncheon_seunghodae.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/chuncheon_seunghodae.jpg', 1, 1, '강원특별자치도', '춘천시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 17. 춘천 용화산 은하수
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 2, '춘천 용화산 은하수', '바위 능선 위의 은하수.', 'PUBLIC', 'NORMAL', '강원특별자치도 춘천시',
       38.0382480, 127.7477690, '2026-05-30 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/chuncheon_yonghwasan.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/chuncheon_yonghwasan.jpg', 1, 1, '강원특별자치도', '춘천시'
FROM DUAL WHERE @post_id IS NOT NULL;

-- 18. 하늘공원 초승달
INSERT INTO post (user_id, region_id, title, content, visibility, status, shooting_location_address,
                  latitude, longitude, shooting_date, view_count, like_count, created_at)
SELECT @user_id, 1, '하늘공원 초승달', '서울 야경 위의 초승달.', 'PUBLIC', 'NORMAL', '서울특별시 마포구 하늘공원로 95',
       37.5673930, 126.8865865, '2026-11-13 22:00:00', 0, 0, NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM post_photo WHERE file_path = '/uploads/posts/2026/12/seoul_haneul_park.jpg');
SET @post_id = (SELECT MAX(p.post_id) FROM post p WHERE p.user_id = @user_id AND NOT EXISTS (SELECT 1 FROM post_photo pp WHERE pp.post_id = p.post_id));
INSERT INTO post_photo (post_id, user_id, file_path, is_representative, is_map_visible, sido, sigungu)
SELECT @post_id, @user_id, '/uploads/posts/2026/12/seoul_haneul_park.jpg', 1, 1, '서울특별시', '마포구'
FROM DUAL WHERE @post_id IS NOT NULL;


COMMIT;
 