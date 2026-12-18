/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.18-MariaDB, for Linux (x86_64)
--
-- Host: localhost    Database: classic_php_store
-- ------------------------------------------------------
-- Server version	10.11.18-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `Admin`
--

DROP TABLE IF EXISTS `Admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `Admin` (
  `admin_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`admin_id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `Admin_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `User` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Admin`
--

LOCK TABLES `Admin` WRITE;
/*!40000 ALTER TABLE `Admin` DISABLE KEYS */;
INSERT INTO `Admin` VALUES
(1,1);
/*!40000 ALTER TABLE `Admin` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Category`
--

DROP TABLE IF EXISTS `Category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `Category` (
  `category_id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Category`
--

LOCK TABLES `Category` WRITE;
/*!40000 ALTER TABLE `Category` DISABLE KEYS */;
INSERT INTO `Category` VALUES
(2,'Fashion Shoes','','2026-12-17 23:19:54',NULL),
(3,'Girls Fashion ','','2026-12-17 23:38:52',NULL);
/*!40000 ALTER TABLE `Category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Customer`
--

DROP TABLE IF EXISTS `Customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `Customer` (
  `customer_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `address` text NOT NULL,
  PRIMARY KEY (`customer_id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `Customer_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `User` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Customer`
--

LOCK TABLES `Customer` WRITE;
/*!40000 ALTER TABLE `Customer` DISABLE KEYS */;
INSERT INTO `Customer` VALUES
(1,2,'xyz'),
(2,3,'xyz');
/*!40000 ALTER TABLE `Customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `OrderDetails`
--

DROP TABLE IF EXISTS `OrderDetails`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `OrderDetails` (
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL CHECK (`quantity` > 0),
  `price_to_purchase` decimal(10,2) NOT NULL,
  PRIMARY KEY (`order_id`,`product_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `OrderDetails_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `Orders` (`order_id`) ON DELETE CASCADE,
  CONSTRAINT `OrderDetails_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `Product` (`product_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `OrderDetails`
--

LOCK TABLES `OrderDetails` WRITE;
/*!40000 ALTER TABLE `OrderDetails` DISABLE KEYS */;
INSERT INTO `OrderDetails` VALUES
(1,6,1,719.00),
(2,12,8,1099.00),
(3,6,1,719.00);
/*!40000 ALTER TABLE `OrderDetails` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Orders`
--

DROP TABLE IF EXISTS `Orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `Orders` (
  `order_id` int(11) NOT NULL AUTO_INCREMENT,
  `customer_id` int(11) DEFAULT NULL,
  `order_date` timestamp NULL DEFAULT current_timestamp(),
  `status` enum('pending','shipped','delivered','cancelled') DEFAULT 'pending',
  `total_amount` decimal(10,2) NOT NULL,
  PRIMARY KEY (`order_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `Orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `Customer` (`customer_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Orders`
--

LOCK TABLES `Orders` WRITE;
/*!40000 ALTER TABLE `Orders` DISABLE KEYS */;
INSERT INTO `Orders` VALUES
(1,2,'2026-12-17 23:56:18','delivered',719.00),
(2,2,'2026-12-18 08:02:37','pending',8792.00),
(3,2,'2026-12-18 09:25:08','pending',719.00);
/*!40000 ALTER TABLE `Orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Payment`
--

DROP TABLE IF EXISTS `Payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `Payment` (
  `payment_id` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` int(11) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_date` timestamp NULL DEFAULT current_timestamp(),
  `status` enum('pending','completed','failed') DEFAULT 'pending',
  PRIMARY KEY (`payment_id`),
  UNIQUE KEY `order_id` (`order_id`),
  CONSTRAINT `Payment_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `Orders` (`order_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Payment`
--

LOCK TABLES `Payment` WRITE;
/*!40000 ALTER TABLE `Payment` DISABLE KEYS */;
INSERT INTO `Payment` VALUES
(1,1,719.00,'2026-12-18 08:30:34','completed'),
(2,2,8792.00,'2026-12-18 08:02:37','pending'),
(3,3,719.00,'2026-12-18 09:25:08','pending');
/*!40000 ALTER TABLE `Payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Product`
--

DROP TABLE IF EXISTS `Product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `Product` (
  `product_id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `company` varchar(255) DEFAULT NULL,
  `image1` varchar(255) DEFAULT NULL,
  `image2` varchar(255) DEFAULT NULL,
  `image3` varchar(255) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `subcategory_id` int(11) NOT NULL,
  `stock` int(11) NOT NULL CHECK (`stock` >= 0),
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`product_id`),
  KEY `subcategory_id` (`subcategory_id`),
  CONSTRAINT `Product_ibfk_1` FOREIGN KEY (`subcategory_id`) REFERENCES `Subcategory` (`subcategory_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Product`
--

LOCK TABLES `Product` WRITE;
/*!40000 ALTER TABLE `Product` DISABLE KEYS */;
INSERT INTO `Product` VALUES
(6,'Tops for Women in Purple | Solid Half Sleeve ','Stay stylish and protected with this women\'s windcheater jacket. Made from durable 100% polyamide, this jacket offers water resistance to keep you dry in light rain. The adjustable hood, elastic cuff and drawstring waist ensure a customized fit and added comfort.\r\n\r\n\r\n\r\nHood: Adjustable hood for added protection against the elements.\r\nPockets: Two side pockets for convenient storage.\r\nCuffs: Elastic sleeves for a snug fit and added warmth. \r\nWaist: Drawstring waist for a customizable fit and enhanced comfort.\r\nClosure: Zip front for easy wearing and removal. \r\nWater-Resistant: Provides protection against light rain and moisture.','Redtape','/var/www/html/classic-php-store/assets/images/products/6b2473873ff4f_RTW0001_1.avif','/var/www/html/classic-php-store/assets/images/products/6b247387405cb_RTW0001_2.avif','/var/www/html/classic-php-store/assets/images/products/6b24738741ba0_RTW0001_3.avif',719.00,3,0,'2026-12-17 23:43:03','2026-12-18 00:49:10'),
(7,'Lifestyle Sneakers for Women','Stay stylish and protected with this women\'s windcheater jacket. Made from durable 100% polyamide, this jacket offers water resistance to keep you dry in light rain. The adjustable hood, elastic cuff and drawstring waist ensure a customized fit and added comfort.\r\n\r\n\r\n\r\nHood: Adjustable hood for added protection against the elements.\r\nPockets: Two side pockets for convenient storage.\r\nCuffs: Elastic sleeves for a snug fit and added warmth. \r\nWaist: Drawstring waist for a customizable fit and enhanced comfort.\r\nClosure: Zip front for easy wearing and removal. \r\nWater-Resistant: Provides protection against light rain and moisture.','Redtape','/var/www/html/classic-php-store/assets/images/products/6b2474bd0a91d_RLL0497_1.avif','/var/www/html/classic-php-store/assets/images/products/6b2474bd0b05e_RLL0497_2.webp','/var/www/html/classic-php-store/assets/images/products/6b2474bd0b48b_RLL0497_4.avif',1100.00,4,9,'2026-12-17 23:48:13','2026-12-18 01:00:25'),
(9,'Pure Leather Premium Oxford Shoes','Stay stylish and protected with this women\'s windcheater jacket. Made from durable 100% polyamide, this jacket offers water resistance to keep you dry in light rain. The adjustable hood, elastic cuff and drawstring waist ensure a customized fit and added comfort.\r\n\r\n\r\n\r\nHood: Adjustable hood for added protection against the elements.\r\nPockets: Two side pockets for convenient storage.\r\nCuffs: Elastic sleeves for a snug fit and added warmth. \r\nWaist: Drawstring waist for a customizable fit and enhanced comfort.\r\nClosure: Zip front for easy wearing and removal. \r\nWater-Resistant: Provides protection against light rain and moisture.','Oxford shoes','/var/www/html/classic-php-store/assets/images/products/6b2478f93a450_NewWebsiteProductImagesArtboard1_ede11e50-e7f0-4e5a-9c92-e073fc9785f3.avif','/var/www/html/classic-php-store/assets/images/products/6b2478f93a99a_NewWebsiteProductImagesArtboard1copy2_ddbc8b25-2bb5-40f6-822c-deaa0e2c0c0e.avif','/var/www/html/classic-php-store/assets/images/products/6b2478f93ad23_NewWebsiteProductImagesArtboard1copy5_a997ccd6-553d-439a-9562-e9784afb6eee.avif',7999.00,4,6,'2026-12-18 00:06:17','2026-12-18 01:00:33'),
(11,'Women\'s Off White Polyamide Graphic Print Windcheater Jacket','Stay stylish and protected with this women\'s windcheater jacket. Made from durable 100% polyamide, this jacket offers water resistance to keep you dry in light rain. The adjustable hood, elastic cuff and drawstring waist ensure a customized fit and added comfort.\r\n\r\n\r\n\r\nHood: Adjustable hood for added protection against the elements.\r\nPockets: Two side pockets for convenient storage.\r\nCuffs: Elastic sleeves for a snug fit and added warmth. \r\nWaist: Drawstring waist for a customizable fit and enhanced comfort.\r\nClosure: Zip front for easy wearing and removal. \r\nWater-Resistant: Provides protection against light rain and moisture.','Redtape','/var/www/html/classic-php-store/assets/images/products/6b248071175a8_RLJ0035M_1.avif','/var/www/html/classic-php-store/assets/images/products/6b24807117cd8_RLJ0035M_2.avif','/var/www/html/classic-php-store/assets/images/products/6b2480711810d_RLJ0035M_3.avif',1599.00,6,1,'2026-12-18 00:38:09','2026-12-18 00:49:01'),
(12,'Maroon Sweatshirt for Women | Sweatshirt for Everyday Sophistication','Experience cozy elegance with RedTape Sweatshirts for Women, designed to bring comfort, warmth, and refined simplicity to your daily wardrobe. This maroon solid sweatshirt with button detailing offers a polished, versatile lookperfect for women who appreciate effortless style. Crafted from a soft cotton-polyester fleece knit, it provides day-long comfort, durability, and a smooth, snug feel, making it an ideal choice for casual outings, everyday wear, or easy layering.\r\n\r\nButton Detailing: Adds a refined touch to the clean, minimal silhouette.\r\nCasual Wear: Perfect for relaxed days, everyday styling, and layering.\r\nSolid Design: Timeless and versatile, suitable for multiple outfit combinations.\r\nSoft Fleece Knit: Cotton-rich blend delivers warmth, comfort, and durability.\r\nFull Sleeves: Ensures complete coverage and a cozy, everyday fit.','RedTape','/var/www/html/classic-php-store/assets/images/products/6b248c719bc47_RLS0076_1_380f0c2a-1765-4877-8e2c-a791f6e7d162.avif','/var/www/html/classic-php-store/assets/images/products/6b248c206f45a_RLS0076_2.avif','/var/www/html/classic-php-store/assets/images/products/6b248ce436817_RLS0076_6.avif',1099.00,6,0,'2026-12-18 01:28:00','2026-12-18 01:31:16'),
(13,'Bright Green Activewear T-Shirt for Women','Stay comfortable and stylish during your everyday activities with Red Tape Womens Activewear Graphic T-Shirt. Crafted from plain jersey knit fabric made of an 88% nylon and 12% elastane blend, this bright green T-shirt offers stretch, breathability, and a regular fit for easy movement. Designed with a round neck and half sleeves, its solid base with graphic detailing makes it ideal for active routines and casual wear.\r\n\r\nNylonElastane Knit Fabric: Plain jersey made from 88% nylon and 12% elastane for stretch and comfort.\r\nRegular Fit Design: Ensures comfortable wear for daily active and casual use.\r\nRound Neck & Half Sleeves: Classic styling that allows ease of movement.\r\nGraphic Activewear Look: Solid bright green base with graphic detail for a modern appeal.\r\nWash Care: Wash with similar colors.','RedTape','/var/www/html/classic-php-store/assets/images/products/6b24eaaaaede1_RWT0049_1.avif','/var/www/html/classic-php-store/assets/images/products/6b24eaaaaf2b8_RWT0049_2.avif','/var/www/html/classic-php-store/assets/images/products/6b24eaaaaf4c6_RWT0049_4.avif',580.00,3,2,'2026-12-18 08:11:22',NULL),
(15,'Rain Eau De Parfum for Women 100ML','Experience Timeless Elegance with Red Tape Eau De Parfum for Men-100ml\r\nRed Tape Eau De Parfum is a premium, long-lasting perfume for men that blends sophistication with freshness. Crafted for the modern man, this luxury fragrance delivers a refined, masculine scent that lingers throughout the day.\r\nInfused with fresh and elegant top notes, it transitions smoothly into deeper, woody undertones making it perfect for both everyday wear.\r\n\r\nPremium Eau De Parfum for Men (100ml)\r\nLong-lasting fragrance that stays fresh all day\r\nSophisticated, elegant, and masculine scent profile\r\nPerfect for daily use, evening wear, and formal events\r\nStylish packaging: ideal for gifting\r\nUpgrade your fragrance collection with Red Tape where luxury meets lasting freshness.\r\nHow to Apply: Spray 2-3 pumps onto pulse points (wrists, neck, behind ears) from 15 cm away for a scent that intensifies with your body heat.\r\nIdeal For: Men seeking a signature cologne that is both bold and refined, perfect for daily use or making a lasting impression.','RedTape','/var/www/html/classic-php-store/assets/images/products/6b24f98ea195c_1_0b401b3f-05ae-4edb-afc5-568b7f91b90c.avif','/var/www/html/classic-php-store/assets/images/products/6b24f98ea1de4_2_ce20298e-3f6a-4198-9c61-93fcf56f1edc.avif','/var/www/html/classic-php-store/assets/images/products/6b24f98ea206c_3_71b70eef-f852-4f43-85fa-ad4ed181592f.avif',1349.00,8,4,'2026-12-18 09:14:54','2026-12-18 09:15:38');
/*!40000 ALTER TABLE `Product` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Shipping`
--

DROP TABLE IF EXISTS `Shipping`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `Shipping` (
  `shipping_id` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` int(11) DEFAULT NULL,
  `shipping_address` text NOT NULL,
  `shipping_date` datetime DEFAULT NULL,
  `status` enum('processing','shipped','delivered') DEFAULT 'processing',
  PRIMARY KEY (`shipping_id`),
  UNIQUE KEY `order_id` (`order_id`),
  CONSTRAINT `Shipping_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `Orders` (`order_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Shipping`
--

LOCK TABLES `Shipping` WRITE;
/*!40000 ALTER TABLE `Shipping` DISABLE KEYS */;
INSERT INTO `Shipping` VALUES
(1,1,'xyz',NULL,'delivered'),
(2,2,'xyz',NULL,'processing'),
(3,3,'xyz',NULL,'processing');
/*!40000 ALTER TABLE `Shipping` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Subcategory`
--

DROP TABLE IF EXISTS `Subcategory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `Subcategory` (
  `subcategory_id` int(11) NOT NULL AUTO_INCREMENT,
  `category_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  PRIMARY KEY (`subcategory_id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `Subcategory_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `Category` (`category_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Subcategory`
--

LOCK TABLES `Subcategory` WRITE;
/*!40000 ALTER TABLE `Subcategory` DISABLE KEYS */;
INSERT INTO `Subcategory` VALUES
(2,2,'Party Shoes',''),
(3,3,'Girls t-shirt',''),
(4,3,'Girls Shoes',''),
(5,3,'Leather',''),
(6,3,'Women\'s Jacket',''),
(7,3,'Sweatshirt',''),
(8,3,'Parfum ',''),
(9,3,'Parfum ','');
/*!40000 ALTER TABLE `Subcategory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `User`
--

DROP TABLE IF EXISTS `User`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `User` (
  `user_id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `role` enum('admin','customer') NOT NULL DEFAULT 'customer',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `User`
--

LOCK TABLES `User` WRITE;
/*!40000 ALTER TABLE `User` DISABLE KEYS */;
INSERT INTO `User` VALUES
(1,'admin','admin@admin.com','$2y$10$EsEDgaGePw9GgJNbSxGobe3TV82TphinElQEfjrq8U0nIjFnJWTTu',NULL,'admin','2026-12-17 22:30:28',NULL),
(2,'Rohit Rawat','rohitrawat891997@gmail.com','$2y$10$XPvgnlD7Ufs.lOXryHInqO.xvV7pRrnbRv53Tfp0HrG6h9NOCWPqy','0000000000','customer','2026-12-17 22:39:12',NULL),
(3,'abc','abc@gmail.com','$2y$10$x68rT14OoB0MXcQwvf.v1O5ITbkrSNB.O5r2Z4bMvvZWHfQgoLBoK','0000000000','customer','2026-12-17 23:54:40',NULL);
/*!40000 ALTER TABLE `User` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-18 17:11:03
