<?php 
include_once("./config/config.php");
include_once("./config/db_connection.php");
require_once("./includes/cart-summary.php");
?>

<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Store Location & Developer Info - Rohit Rawat</title>
        <link rel="stylesheet" href="./assets/css/styles.css">
        <link rel="stylesheet" href="./assets/css/store-location-styles.css">
    </head>
    <body>
        <?php include_once("./includes/header.php"); ?>
        <main class="store-page">
            <section class="store-hero">
                <div class="container">
                    <h1>Our Store Location</h1>
                    <p class="tagline">Visit us in East Delhi or connect online</p>
                </div>
            </section>

            <section class="map-section container">
                <iframe
                    src="https://google.com"
                    width="100%" 
                    height="350" 
                    style="border:0; border-radius: 8px;" 
                    allowfullscreen="" 
                    loading="lazy"
                    referrerpolicy="no-referrer-when-downgrade">
                </iframe>
            </section>

            <section class="stores-section container">
                <h2>Store & Owner Details</h2>
                <div class="stores-grid">
                    <div class="store-card">
                        <i class="fas fa-store"></i>
                        <h3>Main Store & Office</h3>
                        <p><strong>Address:</strong> Old Kondali, Pandit Mohalla, East Delhi, Delhi 110096</p>
                        <p><strong>Hours:</strong> Mon – Sat 10 AM – 8 PM</p>
                        <p><strong>Phone:</strong> +91 95823 25572</p>
                    </div>
                    <div class="store-card">
                        <i class="fas fa-user-tie"></i>
                        <h3>Developer & Founder</h3>
                        <p><strong>Name:</strong> Rohit Rawat (DevOps Engineer)</p>
                        <p><strong>Current Role:</strong> Delta360 Services Pvt Ltd</p>
                        <p><strong>Education:</strong> Pursuing MCA, Integral University</p>
                    </div>
                    <div class="store-card">
                        <i class="fas fa-globe"></i>
                        <h3>Connect Online</h3>
                        <p><strong>GitHub:</strong> <a href="https://github.com/RohitCloudOpsX" target="_blank" rel="noopener noreferrer">github.com/RohitCloudOpsX</a></p>
                        <p><strong>LinkedIn:</strong> <a href="https://www.linkedin.com/in/rohit-rawat-7383091a7/" target="_blank" rel="noopener noreferrer">linkedin.com/in/rohit-rawat-7383091a7</a></p>
                        <p><strong>Email:</strong> rohitrawat891997@gmail.com</p>
                    </div>
                </div>
            </section>
        </main>
        <?php include_once("./includes/footer.php"); ?>
    </body>
</html>
