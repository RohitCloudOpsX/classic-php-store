<?php
require_once("./config/config.php");
require_valid_csrf_token();
require_once("./config/db_connection.php");
require_once("./includes/cart-summary.php");

if (!isset($_SESSION["user_id"]) || !isset($_SESSION["email"])) {
    header("location:sign-in.php");
    exit;
}

function getProductByID($connection, $productID) {
    $statement = mysqli_prepare($connection, "SELECT * FROM Product WHERE product_id = ?");
    mysqli_stmt_bind_param($statement, "i", $productID);
    mysqli_stmt_execute($statement);
    return mysqli_fetch_assoc(mysqli_stmt_get_result($statement)) ?: null;
}

function getTotal($products) {
    $res = 0;
    foreach ($products as $product) {
        $res += $product["subtotal"];
    }
    return $res;
}

function getAddedToCartProducts($connection, $cart) {
    $products = [];
    foreach ($cart as $productID => $qty) {
        $product = getProductByID($connection, $productID);
        if ($product !== null && $product["stock"] >= $qty) {
            $product["subtotal"] = $qty * $product["price"];
            $product["qty"] = $qty;
            array_push($products, $product);
        }
    }
    return $products;
}

function getUserInfo($connection, $userID) {
    $statement = mysqli_prepare($connection, "SELECT Customer.address, User.phone FROM User JOIN Customer ON Customer.user_id = User.user_id WHERE User.user_id = ?");
    mysqli_stmt_bind_param($statement, "i", $userID);
    mysqli_stmt_execute($statement);
    return mysqli_fetch_assoc(mysqli_stmt_get_result($statement)) ?: null;
}

function getCustomerIDByUserID($connection, $userID) {
    $statement = mysqli_prepare($connection, "SELECT customer_id FROM Customer WHERE user_id = ?");
    mysqli_stmt_bind_param($statement, "i", $userID);
    mysqli_stmt_execute($statement);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($statement));
    if (!$row) {
        throw new RuntimeException("Customer record not found.");
    }
    return (int)$row["customer_id"];
}

function createOrder($connection, $customerID, $total) {
    $query = "
    insert into Orders(customer_id, status, total_amount)
    values (?, 'pending', ?);
    ";
    $statement = mysqli_prepare($connection, $query);

    mysqli_stmt_bind_param($statement, "id", $customerID, $total);
    mysqli_stmt_execute($statement);
    return mysqli_insert_id($connection);
}

function createOrderDetails($connection, $orderID, $productID, $qty, $priceToPurchase) {
    $query = "
    insert into OrderDetails(order_id, product_id, quantity, price_to_purchase)
    values (?, ?, ?, ?);
    ";
    $statement = mysqli_prepare($connection, $query);

    mysqli_stmt_bind_param($statement, "iiid", $orderID, $productID, $qty, $priceToPurchase);
    mysqli_stmt_execute($statement);
}

function updateStock($connection, $qty, $productID) {
    $query = "
        update Product
        set stock = stock - ?
        where product_id = ?;
    ";
    $statement = mysqli_prepare($connection, $query);

    mysqli_stmt_bind_param($statement, "ii", $qty, $productID);
    mysqli_stmt_execute($statement);
}

function createPayment($connection, $orderID, $total) {
    $statement = mysqli_prepare($connection, "INSERT INTO Payment(order_id, amount, status) VALUES (?, ?, 'pending')");
    mysqli_stmt_bind_param($statement, "id", $orderID, $total);
    mysqli_stmt_execute($statement);
}

function createShipping($connection, $orderID, $shippingAddress) {
    $statement = mysqli_prepare($connection, "INSERT INTO Shipping(order_id, shipping_address, status) VALUES (?, ?, 'processing')");
    mysqli_stmt_bind_param($statement, "is", $orderID, $shippingAddress);
    mysqli_stmt_execute($statement);
}

$userInfo = getUserInfo($connection, (int)$_SESSION["user_id"]);
if ($userInfo === null) {
    header("location:my-cart.php");
    exit;
}

$products = getAddedToCartProducts($connection, $_SESSION["cart"] ?? []);
$total = getTotal($products);

if (isset($_POST["place_order"])) {
    $shippingAddr = trim((string)($_POST["shipping_address"] ?? ""));
    if ($shippingAddr === "" || empty($products)) {
        http_response_code(400);
        exit("A shipping address and at least one in-stock item are required.");
    }
    $userID = $_SESSION["user_id"];
    $customerID = getCustomerIDByUserID($connection, $userID);

    mysqli_begin_transaction($connection);

    try {
        $orderID = createOrder($connection, $customerID, $total);

        foreach ($products as $product) {
            createOrderDetails($connection, $orderID, $product["product_id"], $product["qty"], $product["price"]);
            updateStock($connection, $product["qty"], $product["product_id"]);
        }

        createPayment($connection, $orderID, $total);

        createShipping($connection, $orderID, $shippingAddr);

        mysqli_commit($connection);
        unset($_SESSION['cart']);

        header("location:order-confirmation.php?order_id=$orderID");
        exit;

    } catch (Throwable $e) {
        mysqli_rollback($connection);
        error_log('Checkout order creation failed: ' . $e->getMessage());
        http_response_code(500);
        exit("Order could not be placed. Please try again.");
    }
}
?>

<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <title>Checkout</title>
        <link rel="stylesheet" href="./assets/css/styles.css">
        <link rel="stylesheet" href="./assets/css/checkout-styles.css">
    </head>
    <body>
        <?php include_once("./includes/header.php"); ?>

        <main class="checkout-page">
            <div class="container">
                <h1>Checkout</h1>
                <?php if (empty($products)) { ?>
                <p class="empty-cart">Your cart is empty. <a href="index.php">Continue Shopping</a></p>
                <?php } else { ?>
                <form method="POST" action="checkout.php">
                    <?php echo csrf_field(); ?>
                    <section class="order-summary">
                        <h2>Order Summary</h2>
                        <table>
                            <thead>
                                <tr><th>Item</th><th>Qty</th><th>Price</th><th>Subtotal</th></tr>
                            </thead>
                            <tbody>
                                <?php foreach($products as $product) { ?>
                                <tr>
                                    <td><?php echo htmlspecialchars($product["name"]); ?></td>
                                    <td><?php echo $product["qty"]; ?></td>
                                    <td><?php echo number_format($product["price"], 2); ?> Rs.</td>
                                    <td><?php echo number_format($product["subtotal"], 2); ?> Rs.</td>
                                </tr>
                                <?php } ?>
                            </tbody>
                            <tfoot>
                                <tr>
                                    <td colspan="3" class="total-label">Total:</td>
                                    <td class="total-amount"><?php echo number_format($total, 2); ?> Rs.</td>
                                </tr>
                            </tfoot>
                        </table>
                    </section>

                    <section class="shipping-info">
                        <h2>Shipping Information</h2>
                        <label>
                            Address
                            <textarea name="shipping_address" required><?php
                                echo htmlspecialchars($userInfo["address"]);
                                ?></textarea>
                        </label>
                        <label>
                            Phone
                            <input type="text" name="shipping_phone"
                                value="<?php echo htmlspecialchars($userInfo["phone"]); ?>">
                        </label>
                    </section>

                    <section class="payment-info">
                        <h2>Payment Method</h2>
                        <label><input type="radio" name="payment_method" value="cod" checked> Cash on Delivery</label>
                    </section>

                    <div class="place-order">
                        <button type="submit" name="place_order" class="btn place-order-btn">
                            Place Order
                        </button>
                    </div>
                </form>
                <?php } ?>
            </div>
        </main>

        <?php include_once("./includes/footer.php"); ?>
    </body>
</html>
