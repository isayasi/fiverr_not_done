-- Create DB and tables (MySQL)
CREATE DATABASE IF NOT EXISTS fiverr_clone;
USE fiverr_clone;

-- users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(100) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  role ENUM('client','freelancer','admin') NOT NULL DEFAULT 'client',
  profile_image VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- categories table
CREATE TABLE IF NOT EXISTS categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description TEXT
);

-- proposals table
CREATE TABLE IF NOT EXISTS proposals (
  id INT AUTO_INCREMENT PRIMARY KEY,
  freelancer_id INT NOT NULL,
  category_id INT,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  base_price DECIMAL(10,2) DEFAULT 0,
  delivery_time INT, -- in days
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (freelancer_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

-- offers table: each client can submit only one offer to a given proposal
CREATE TABLE IF NOT EXISTS offers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  proposal_id INT NOT NULL,
  client_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  delivery_days INT NOT NULL,
  message TEXT,
  status ENUM('pending', 'accepted', 'rejected', 'cancelled') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (proposal_id) REFERENCES proposals(id) ON DELETE CASCADE,
  FOREIGN KEY (client_id) REFERENCES users(id) ON DELETE CASCADE,
  -- enforce unique client-proposal pair
  UNIQUE KEY ux_proposal_client (proposal_id, client_id)
);

-- Insert sample categories
INSERT INTO categories (name, description) VALUES 
('Web Development', 'Website and web application development services'),
('Graphic Design', 'Logo, banner, and other graphic design services'),
('Content Writing', 'Article, blog post, and copywriting services'),
('Digital Marketing', 'SEO, social media, and online marketing services');

-- Insert sample users (passwords are all 'password123')
INSERT INTO users (username, email, password_hash, first_name, last_name, role) VALUES 
('admin', 'admin@fiverrclone.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Admin', 'User', 'admin'),
('john_client', 'john@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John', 'Client', 'client'),
('sarah_designer', 'sarah@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Sarah', 'Designer', 'freelancer'),
('mike_developer', 'mike@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Mike', 'Developer', 'freelancer');

-- Insert sample proposals
INSERT INTO proposals (freelancer_id, category_id, title, description, base_price, delivery_time) VALUES 
(3, 2, 'Professional Logo Design', 'I will design a professional logo for your business with 3 concepts and unlimited revisions', 50.00, 3),
(3, 2, 'Social Media Banner Design', 'Custom social media banners for all platforms with modern design', 30.00, 2),
(4, 1, 'WordPress Website Development', 'Complete WordPress website with responsive design and 5 pages', 200.00, 7),
(4, 1, 'E-commerce Website', 'Full e-commerce website with product management and payment integration', 500.00, 14);