-- Создание таблиц
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    avatar_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS artists (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    bio TEXT,
    avatar_url TEXT
);

CREATE TABLE IF NOT EXISTS albums (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    artist_id UUID REFERENCES artists(id) ON DELETE CASCADE,
    cover_url TEXT,
    release_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS tracks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    artist_id UUID REFERENCES artists(id) ON DELETE CASCADE,
    album_id UUID REFERENCES albums(id) ON DELETE SET NULL,
    duration INTEGER NOT NULL,
    audio_url TEXT NOT NULL,
    cover_url TEXT,
    track_number INTEGER,
    plays_count INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS playlists (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    cover_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS playlist_tracks (
    playlist_id UUID REFERENCES playlists(id) ON DELETE CASCADE,
    track_id UUID REFERENCES tracks(id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (playlist_id, track_id)
);

CREATE TABLE IF NOT EXISTS favorite_tracks (
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    track_id UUID REFERENCES tracks(id) ON DELETE CASCADE,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, track_id)
);

-- Индексы для поиска
CREATE INDEX IF NOT EXISTS idx_tracks_title ON tracks(title);
CREATE INDEX IF NOT EXISTS idx_artists_name ON artists(name);
CREATE INDEX IF NOT EXISTS idx_albums_title ON albums(title);

-- Вставка тестовых данных
INSERT INTO artists (id, name, bio) VALUES 
('11111111-1111-1111-1111-111111111111', 'The Weeknd', 'Canadian singer and songwriter'),
('22222222-2222-2222-2222-222222222222', 'Drake', 'Canadian rapper and singer'),
('33333333-3333-3333-3333-333333333333', 'Taylor Swift', 'American singer-songwriter')
ON CONFLICT (id) DO NOTHING;

INSERT INTO albums (id, title, artist_id, cover_url, release_date) VALUES 
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'After Hours', '11111111-1111-1111-1111-111111111111', 'https://picsum.photos/300/300?random=1', '2020-03-20'),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Scorpion', '22222222-2222-2222-2222-222222222222', 'https://picsum.photos/300/300?random=2', '2018-06-29'),
('cccccccc-cccc-cccc-cccc-cccccccccccc', 'Midnights', '33333333-3333-3333-3333-333333333333', 'https://picsum.photos/300/300?random=3', '2022-10-21')
ON CONFLICT (id) DO NOTHING;

INSERT INTO tracks (id, title, artist_id, album_id, duration, audio_url, cover_url, track_number) VALUES 
('t1t1t1t1-t1t1-t1t1-t1t1-t1t1t1t1t1t1', 'Blinding Lights', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 200, '/audio/blinding_lights.mp3', 'https://picsum.photos/300/300?random=4', 1),
('t2t2t2t2-t2t2-t2t2-t2t2-t2t2t2t2t2t2', 'In Your Eyes', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 234, '/audio/in_your_eyes.mp3', 'https://picsum.photos/300/300?random=5', 2),
('t3t3t3t3-t3t3-t3t3-t3t3-t3t3t3t3t3t3', 'God''s Plan', '22222222-2222-2222-2222-222222222222', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 198, '/audio/gods_plan.mp3', 'https://picsum.photos/300/300?random=6', 1),
('t4t4t4t4-t4t4-t4t4-t4t4-t4t4t4t4t4t4', 'Nice For What', '22222222-2222-2222-2222-222222222222', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 210, '/audio/nice_for_what.mp3', 'https://picsum.photos/300/300?random=7', 2),
('t5t5t5t5-t5t5-t5t5-t5t5-t5t5t5t5t5t5', 'Anti-Hero', '33333333-3333-3333-3333-333333333333', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 200, '/audio/anti_hero.mp3', 'https://picsum.photos/300/300?random=8', 1)
ON CONFLICT (id) DO NOTHING;