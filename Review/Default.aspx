<%@ Page Title="Home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="Review.Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="TitleContent" runat="server">
    Home | FlipBurger
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
    <link rel="stylesheet" href="sabrina.css" />
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
    
    
    <div class="banner-section">
        <img src="Images/banner.gif" alt="FlipBurger" class="banner-gif" />
        <div class="banner-overlay">
            
            <asp:HyperLink ID="lnkOrderNow" runat="server" NavigateUrl="~/Menu.aspx" 
                CssClass="order-button">ORDER NOW</asp:HyperLink>
        </div>
    </div>
    
   
    <div class="stats-section">
        <div class="stats-container">
            <h2 class="stats-title">OUR ACHIEVEMENTS</h2>
            <div class="stats-grid">
                <div class="stat-box">
                    <div class="stat-number">100+</div>
                    <div class="stat-label">Happy Customers</div>
                </div>
                
                <div class="stat-box">
                    <div class="stat-number">200+</div>
                    <div class="stat-label">Burgers Sold</div>
                </div>
                
                <div class="stat-box">
                    <div class="stat-number">98%</div>
                    <div class="stat-label">Satisfaction Rate</div>
                </div>
                
                <div class="stat-box">
                    <div class="stat-number">4.9/5</div>
                    <div class="stat-label">Customer Rating</div>
                </div>
            </div>
        </div>
    </div>
    
   
    <div class="features-section">
        <div class="features-container">
            <h2 class="features-title">WHY CHOOSE FLIPBURGER?</h2>
            <div class="features-grid">
                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-fire"></i>
                    </div>
                    <h3>Freshly Made</h3>
                    <p>Every burger made fresh when you order. No pre-made patties.</p>
                </div>
                
                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-leaf"></i>
                    </div>
                    <h3>Quality Ingredients</h3>
                    <p>Premium beef, fresh vegetables, and the best cheeses.</p>
                </div>
                
                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-shipping-fast"></i>
                    </div>
                    <h3>Fast Delivery</h3>
                    <p>Hot and fresh delivery in 30 minutes or less.</p>
                </div>
            </div>
        </div>
    </div>
    
    
    <div class="promo-section">
        <div class="container">
            <h2 class="promo-title">SPECIAL OFFER!</h2>
            <div class="promo-code">FLIP25</div>
            <p class="promo-text">
                Get 25% OFF your order when you use this code. 
                Special for Fl!p Member only.
            </p>
        </div>
    </div>
    
  
</asp:Content>

<asp:Content ID="Content4" ContentPlaceHolderID="ScriptsContent" runat="server">
    <script>
        // Simple cart initialization
        document.addEventListener('DOMContentLoaded', function () {
            // Initialize cart if not exists
            if (!localStorage.getItem('flipburger_cart')) {
                localStorage.setItem('flipburger_cart', '[]');
            }

            // Update cart count
            updateCartCount();
        });

        function updateCartCount() {
            const cart = JSON.parse(localStorage.getItem('flipburger_cart')) || [];
            const cartCount = document.getElementById('cartCount');
            if (cartCount) {
                cartCount.textContent = cart.length;
            }
        }

        // Simple add to cart function
        function addToCart(itemName, price) {
            const cart = JSON.parse(localStorage.getItem('flipburger_cart')) || [];

            // Add item
            cart.push({
                name: itemName,
                price: price,
                quantity: 1,
                date: new Date().toISOString()
            });

            // Save cart
            localStorage.setItem('flipburger_cart', JSON.stringify(cart));

            // Update count
            updateCartCount();

            // Simple alert
            alert(itemName + " has been added to your cart!");
        }
    </script>
</asp:Content>