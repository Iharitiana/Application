CREATE DATABASE IF NOT EXISTS application CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE application;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100),
    prenom VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255),
    type ENUM('admin', 'user')
);

CREATE TABLE posts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    text TEXT,
    admin_id INT,
    date DATETIME,
    FOREIGN KEY (admin_id) REFERENCES users(id)
);

CREATE TABLE images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT,
    image_path VARCHAR(255),
    FOREIGN KEY (post_id) REFERENCES posts(id)
);