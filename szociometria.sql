-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Gép: 127.0.0.1
-- Létrehozás ideje: 2026. Máj 03. 00:22
-- Kiszolgáló verziója: 10.4.32-MariaDB
-- PHP verzió: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Adatbázis: `szociometria`
--
CREATE DATABASE IF NOT EXISTS `szociometria` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_hungarian_ci;
USE `szociometria`;

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `questions`
--

DROP TABLE IF EXISTS `questions`;
CREATE TABLE `questions` (
  `id` int(11) NOT NULL,
  `text` text NOT NULL,
  `type` enum('positive','negative') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `responses`
--

DROP TABLE IF EXISTS `responses`;
CREATE TABLE `responses` (
  `id` int(11) NOT NULL,
  `voter_student_id` int(11) NOT NULL,
  `question_id` int(11) NOT NULL,
  `target_student_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;


-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `students`
--

DROP TABLE IF EXISTS `students`;
CREATE TABLE `students` (
  `id` int(11) NOT NULL,
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `gender` enum('m','f') NOT NULL DEFAULT 'm',
  `class_group` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

--
-- A tábla adatainak kiíratása `students`
--

INSERT INTO `students` (`id`, `code`, `name`, `gender`, `class_group`) VALUES
(1, 'T01', 'Tanuló 01', 'f', NULL),
(2, 'T02', 'Tanuló 02', 'm', NULL),
(3, 'T03', 'Tanuló 03', 'f', NULL),
(4, 'T04', 'Tanuló 04', 'm', NULL),
(5, 'T05', 'Tanuló 05', 'f', NULL),
(6, 'T06', 'Tanuló 06', 'm', NULL),
(7, 'T07', 'Tanuló 07', 'f', NULL),
(8, 'T08', 'Tanuló 08', 'm', NULL),
(9, 'T09', 'Tanuló 09', 'f', NULL),
(10, 'T10', 'Tanuló 10', 'm', NULL),
(11, 'T11', 'Tanuló 11', 'f', NULL),
(12, 'T12', 'Tanuló 12', 'm', NULL),
(13, 'T13', 'Tanuló 13', 'f', NULL),
(14, 'T14', 'Tanuló 14', 'm', NULL),
(15, 'T15', 'Tanuló 15', 'f', NULL),
(16, 'T16', 'Tanuló 16', 'm', NULL),
(17, 'T17', 'Tanuló 17', 'f', NULL),
(18, 'T18', 'Tanuló 18', 'm', NULL),
(19, 'T19', 'Tanuló 19', 'f', NULL),
(20, 'T20', 'Tanuló 20', 'm', NULL),
(21, 'T21', 'Tanuló 21', 'f', NULL),
(22, 'T22', 'Tanuló 22', 'm', NULL),
(23, 'T23', 'Tanuló 23', 'f', NULL),
(24, 'T24', 'Tanuló 24', 'm', NULL),
(25, 'T25', 'Tanuló 25', 'f', NULL),
(26, 'T26', 'Tanuló 26', 'm', NULL);

--
-- Indexek a kiírt táblákhoz
--

--
-- A tábla indexei `questions`
--
ALTER TABLE `questions`
  ADD PRIMARY KEY (`id`);

--
-- A tábla indexei `responses`
--
ALTER TABLE `responses`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_response` (`voter_student_id`,`question_id`,`target_student_id`),
  ADD KEY `target_student_id` (`target_student_id`),
  ADD KEY `question_id` (`question_id`);

--
-- A tábla indexei `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- A kiírt táblák AUTO_INCREMENT értéke
--

--
-- AUTO_INCREMENT a táblához `responses`
--
ALTER TABLE `responses`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=298;

--
-- AUTO_INCREMENT a táblához `students`
--
ALTER TABLE `students`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- Megkötések a kiírt táblákhoz
--

--
-- Megkötések a táblához `responses`
--
ALTER TABLE `responses`
  ADD CONSTRAINT `responses_ibfk_1` FOREIGN KEY (`voter_student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `responses_ibfk_2` FOREIGN KEY (`target_student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `responses_ibfk_3` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
