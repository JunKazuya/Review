<%@ Page Title="Reviews" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" 
    CodeBehind="review.aspx.cs" Inherits="Review.review" EnableEventValidation="false" %>

<asp:Content ID="Content1" ContentPlaceHolderID="TitleContent" runat="server">
    Reviews | FlipBurger
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
    <link rel="stylesheet" href="review.css" />
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
    
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>
    
    <div class="reviews-container">
        <h1 class="page-title">Customer Reviews</h1>
        <p class="page-subtitle">Share your experience with FlipBurger!</p>
        
        <div class="review-form-section">
            <h2><i class="fas fa-pencil-alt"></i> Submit Your Review</h2>
            
            <asp:Panel ID="pnlReviewForm" runat="server" CssClass="review-form">
                <div class="form-group">
                    <label for="txtName">Your Name *</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="form-control" 
                        placeholder="Enter your name" MaxLength="100"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvName" runat="server" 
                        ControlToValidate="txtName" ErrorMessage="Name is required" 
                        CssClass="error-message" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                
                <div class="form-group">
                    <label for="txtEmail">Email Address</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" 
                        TextMode="Email" placeholder="Enter your email" MaxLength="100"></asp:TextBox>
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" 
                        ControlToValidate="txtEmail" ErrorMessage="Invalid email format" 
                        ValidationExpression="^\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*$"
                        CssClass="error-message" Display="Dynamic"></asp:RegularExpressionValidator>
                </div>
                
                <div class="form-group">
                    <label>Your Rating *</label>
                    <div class="rating-stars">
                        <asp:HiddenField ID="hdnRating" runat="server" Value="0" />
                        <span class="star" data-value="1"><i class="far fa-star"></i></span>
                        <span class="star" data-value="2"><i class="far fa-star"></i></span>
                        <span class="star" data-value="3"><i class="far fa-star"></i></span>
                        <span class="star" data-value="4"><i class="far fa-star"></i></span>
                        <span class="star" data-value="5"><i class="far fa-star"></i></span>
                    </div>
                    <asp:CustomValidator ID="cvRating" runat="server" 
                        ErrorMessage="Please select a rating" CssClass="error-message"
                        Display="Dynamic" ClientValidationFunction="validateRating"></asp:CustomValidator>
                </div>
                
                <div class="form-group">
                    <label for="txtComment">Your Review *</label>
                    <asp:TextBox ID="txtComment" runat="server" CssClass="form-control" 
                        TextMode="MultiLine" Rows="5" placeholder="Share your experience..."
                        MaxLength="2000"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvComment" runat="server" 
                        ControlToValidate="txtComment" ErrorMessage="Review comment is required" 
                        CssClass="error-message" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                
                <div class="form-actions">
                    <asp:Button ID="btnSubmit" runat="server" Text="Submit Review" 
                        CssClass="btn-submit" OnClientClick="return submitReviewViaAjax(event);" />
                    <asp:Button ID="btnReset" runat="server" Text="Clear Form" 
                        CssClass="btn-reset" OnClientClick="clearForm(); return false;" />
                </div>
                
                <asp:Label ID="lblMessage" runat="server" CssClass="message-label" 
                    Visible="false"></asp:Label>
            </asp:Panel>
        </div>
        
        <div id="editModal" class="modal" style="display: none;">
            <div class="modal-content">
                <span class="close-modal" onclick="closeEditModal()">&times;</span>
                <h3><i class="fas fa-edit"></i> Edit Your Review</h3>
                
                <asp:HiddenField ID="hdnEditReviewID" runat="server" Value="0" />
                
                <div class="form-group">
                    <label>Your Name *</label>
                    <asp:TextBox ID="txtEditName" runat="server" CssClass="form-control" 
                        placeholder="Enter your name" MaxLength="100"></asp:TextBox>
                </div>
                
                <div class="form-group">
                    <label>Email Address</label>
                    <asp:TextBox ID="txtEditEmail" runat="server" CssClass="form-control" 
                        TextMode="Email" placeholder="Enter your email" MaxLength="100"></asp:TextBox>
                </div>
                
                <div class="form-group">
                    <label>Your Rating *</label>
                    <div class="edit-rating-stars">
                        <asp:HiddenField ID="hdnEditRating" runat="server" Value="0" />
                        <span class="edit-star" data-value="1"><i class="far fa-star"></i></span>
                        <span class="edit-star" data-value="2"><i class="far fa-star"></i></span>
                        <span class="edit-star" data-value="3"><i class="far fa-star"></i></span>
                        <span class="edit-star" data-value="4"><i class="far fa-star"></i></span>
                        <span class="edit-star" data-value="5"><i class="far fa-star"></i></span>
                    </div>
                </div>
                
                <div class="form-group">
                    <label>Your Review *</label>
                    <asp:TextBox ID="txtEditComment" runat="server" CssClass="form-control" 
                        TextMode="MultiLine" Rows="5" placeholder="Share your experience..."
                        MaxLength="2000"></asp:TextBox>
                </div>
                
                <div class="modal-actions">
                    <asp:Button ID="btnUpdateReview" runat="server" Text="Update Review" 
                        CssClass="btn-update" OnClientClick="return updateReviewViaAjax(event);" />
                    <asp:Button ID="btnDeleteReview" runat="server" Text="Delete Review" 
                        CssClass="btn-delete" OnClientClick="return confirmDeleteAndDelete(event);" />
                    <button type="button" class="btn-cancel" onclick="closeEditModal()">Cancel</button>
                </div>
                
                <asp:Label ID="lblEditMessage" runat="server" CssClass="message-label" 
                    Visible="false"></asp:Label>
            </div>
        </div>
        
        <div class="reviews-display-section">
            <h2><i class="fas fa-comments"></i> What Our Customers Say</h2>
            
            <div class="reviews-stats">
                <div class="average-rating">
                    <div class="avg-rating-number">
                        <asp:Literal ID="litAverageRating" runat="server" Text="0.0"></asp:Literal>
                    </div>
                    <div class="avg-rating-stars">
                        <asp:Literal ID="litAverageRatingStars" runat="server"></asp:Literal>
                    </div>
                    <div class="total-reviews">
                        Based on <asp:Literal ID="litTotalReviews" runat="server" Text="0"></asp:Literal> reviews
                    </div>
                </div>
                
                <div class="rating-distribution">
                    <h4>Rating Distribution</h4>
                    <asp:Repeater ID="rptRatingDistribution" runat="server">
                        <ItemTemplate>
                            <div class="distribution-row">
                                <span class="rating-label"><%# Eval("Rating") %> stars</span>
                                <div class="distribution-bar">
                                    <div class="distribution-fill" style="width: <%# Eval("Percentage") %>%"></div>
                                </div>
                                <span class="rating-count"><%# Eval("Count") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
            
            <div class="reviews-list">
                <asp:Repeater ID="rptReviews" runat="server" OnItemDataBound="rptReviews_ItemDataBound">
                    <ItemTemplate>
                        <div class="review-card" data-review-id='<%# Eval("ReviewID") %>'>
                            <div class="review-header">
                                <div class="reviewer-info">
                                    <div class="reviewer-name"><%# Eval("CustomerName") %></div>
                                    <div class="review-date">
                                        <i class="far fa-calendar"></i> 
                                        <%# FormatDate(Eval("ReviewDate")) %>
                                    </div>
                                </div>
                                <div class="review-rating">
                                    <asp:Literal ID="litStars" runat="server"></asp:Literal>
                                </div>
                            </div>
                            <div class="review-comment">
                                <%# Eval("Comment") %>
                            </div>
                            <div class="review-actions">
                                <asp:Button ID="btnEdit" runat="server" Text="Edit" CssClass="btn-edit" Visible="false" />
                                <asp:Button ID="btnDelete" runat="server" Text="Delete" CssClass="btn-delete" Visible="false" />
                            </div>
                        </div>
                    </ItemTemplate>
                    <AlternatingItemTemplate>
                        <div class="review-card alt" data-review-id='<%# Eval("ReviewID") %>'>
                            <div class="review-header">
                                <div class="reviewer-info">
                                    <div class="reviewer-name"><%# Eval("CustomerName") %></div>
                                    <div class="review-date">
                                        <i class="far fa-calendar"></i> 
                                        <%# FormatDate(Eval("ReviewDate")) %>
                                    </div>
                                </div>
                                <div class="review-rating">
                                    <asp:Literal ID="Literal1" runat="server"></asp:Literal>
                                </div>
                            </div>
                            <div class="review-comment">
                                <%# Eval("Comment") %>
                            </div>
                            <div class="review-actions">
                                <asp:Button ID="Button1" runat="server" Text="Edit" CssClass="btn-edit" Visible="false" />
                                <asp:Button ID="Button2" runat="server" Text="Delete" CssClass="btn-delete" Visible="false" />
                            </div>
                        </div>
                    </AlternatingItemTemplate>
                </asp:Repeater>
                
                <asp:Label ID="lblNoReviews" runat="server" Text="No reviews yet. Be the first to review!" 
                    CssClass="no-reviews-message" Visible="false"></asp:Label>
            </div>
        </div>
    </div>
    
</asp:Content>

<asp:Content ID="Content4" ContentPlaceHolderID="ScriptsContent" runat="server">
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            initializeStarRating();
            initializeEditStarRating();
        });

        function initializeStarRating() {
            const stars = document.querySelectorAll('.rating-stars .star');
            const hiddenRating = document.getElementById('<%= hdnRating.ClientID %>');

            if (!stars.length || !hiddenRating) return;

            stars.forEach(star => {
                star.addEventListener('click', function () {
                    const value = parseInt(this.getAttribute('data-value'));
                    hiddenRating.value = value;
                    updateStars(value, stars);
                });

                star.addEventListener('mouseover', function () {
                    const value = parseInt(this.getAttribute('data-value'));
                    updateStars(value, stars);
                });

                star.addEventListener('mouseout', function () {
                    const currentValue = parseInt(hiddenRating.value) || 0;
                    updateStars(currentValue, stars);
                });
            });
        }

        function initializeEditStarRating() {
            const editStars = document.querySelectorAll('.edit-rating-stars .edit-star');
            const hiddenEditRating = document.getElementById('<%= hdnEditRating.ClientID %>');

            if (!editStars.length || !hiddenEditRating) return;

            editStars.forEach(star => {
                star.addEventListener('click', function () {
                    const value = parseInt(this.getAttribute('data-value'));
                    hiddenEditRating.value = value;
                    updateStars(value, editStars);
                });

                star.addEventListener('mouseover', function () {
                    const value = parseInt(this.getAttribute('data-value'));
                    updateStars(value, editStars);
                });

                star.addEventListener('mouseout', function () {
                    const currentValue = parseInt(hiddenEditRating.value) || 0;
                    updateStars(currentValue, editStars);
                });
            });
        }

        function updateStars(value, stars) {
            stars.forEach((s, index) => {
                const starIcon = s.querySelector('i');
                if (starIcon) {
                    if (index < value) {
                        starIcon.className = 'fas fa-star';
                        s.classList.add('selected');
                    } else {
                        starIcon.className = 'far fa-star';
                        s.classList.remove('selected');
                    }
                }
            });
        }

        function validateRating(source, args) {
            const ratingInput = document.getElementById('<%= hdnRating.ClientID %>');
            if (ratingInput) {
                args.IsValid = (parseInt(ratingInput.value) > 0);
            } else {
                args.IsValid = false;
            }
        }

        function clearForm() {
            document.getElementById('<%= txtName.ClientID %>').value = '';
            document.getElementById('<%= txtEmail.ClientID %>').value = '';
            document.getElementById('<%= txtComment.ClientID %>').value = '';
            document.getElementById('<%= hdnRating.ClientID %>').value = '0';

            const stars = document.querySelectorAll('.rating-stars .star');
            updateStars(0, stars);

            return false;
        }

        function editReview(reviewId) {
            document.getElementById('<%= hdnEditReviewID.ClientID %>').value = reviewId;
            document.getElementById('editModal').style.display = 'block';

            const editMessage = document.getElementById('<%= lblEditMessage.ClientID %>');
            if (editMessage) {
                editMessage.style.display = 'none';
            }

            fetchReviewData(reviewId);
            return false;
        }

        function fetchReviewData(reviewId) {
            document.getElementById('<%= txtEditName.ClientID %>').value = 'Loading...';
            document.getElementById('<%= txtEditComment.ClientID %>').value = 'Loading...';

            PageMethods.GetReviewData(reviewId, onSuccess, onError);

            function onSuccess(result) {
                if (result && !result.error) {
                    const review = result;

                    document.getElementById('<%= txtEditName.ClientID %>').value = review.CustomerName || '';
                    document.getElementById('<%= txtEditEmail.ClientID %>').value = review.Email || '';
                    document.getElementById('<%= hdnEditRating.ClientID %>').value = review.Rating || 0;
                    document.getElementById('<%= txtEditComment.ClientID %>').value = review.Comment || '';
                    
                    const editStars = document.querySelectorAll('.edit-rating-stars .edit-star');
                    updateStars(review.Rating || 0, editStars);
                } else {
                    showNotification('Error: ' + (result?.error || 'Unknown error'), 'error');
                    closeEditModal();
                }
            }
            
            function onError(error) {
                showNotification('Error loading review data.', 'error');
                closeEditModal();
            }
        }
        
        function submitReviewViaAjax(event) {
            event.preventDefault();
            
            if (!Page_ClientValidate()) {
                return false;
            }
            
            const name = document.getElementById('<%= txtName.ClientID %>').value;
            const email = document.getElementById('<%= txtEmail.ClientID %>').value;
            const rating = document.getElementById('<%= hdnRating.ClientID %>').value;
            const comment = document.getElementById('<%= txtComment.ClientID %>').value;
            
            const submitBtn = document.getElementById('<%= btnSubmit.ClientID %>');
            const originalText = submitBtn.value;
            submitBtn.value = 'Submitting...';
            submitBtn.disabled = true;
            
            PageMethods.SubmitReview(name, email, rating, comment, onSubmitSuccess, onSubmitError);
            
            function onSubmitSuccess(result) {
                if (result && result.success) {
                    showNotification('Review submitted successfully!', 'success');
                    
                    document.getElementById('<%= txtName.ClientID %>').value = '';
                    document.getElementById('<%= txtEmail.ClientID %>').value = '';
                    document.getElementById('<%= txtComment.ClientID %>').value = '';
                    document.getElementById('<%= hdnRating.ClientID %>').value = '0';
                    
                    const stars = document.querySelectorAll('.rating-stars .star');
                    updateStars(0, stars);
                    
                    setTimeout(() => {
                        window.location.reload();
                    }, 1500);
                } else {
                    showNotification('Submit failed: ' + (result?.message || 'Unknown error'), 'error');
                    submitBtn.value = originalText;
                    submitBtn.disabled = false;
                }
            }
            
            function onSubmitError(error) {
                showNotification('Error submitting review.', 'error');
                submitBtn.value = originalText;
                submitBtn.disabled = false;
            }
            
            return false;
        }
        
        function updateReviewViaAjax(event) {
            event.preventDefault();
            
            const reviewId = document.getElementById('<%= hdnEditReviewID.ClientID %>').value;
            const name = document.getElementById('<%= txtEditName.ClientID %>').value;
            const email = document.getElementById('<%= txtEditEmail.ClientID %>').value;
            const rating = document.getElementById('<%= hdnEditRating.ClientID %>').value;
            const comment = document.getElementById('<%= txtEditComment.ClientID %>').value;
            
            const updateBtn = document.getElementById('<%= btnUpdateReview.ClientID %>');
            const originalText = updateBtn.value;
            updateBtn.value = 'Updating...';
            updateBtn.disabled = true;

            PageMethods.UpdateReview(reviewId, name, email, rating, comment, onUpdateSuccess, onUpdateError);

            function onUpdateSuccess(result) {
                if (result && result.success) {
                    showNotification('Review updated successfully!', 'success');

                    setTimeout(() => {
                        closeEditModal();
                        window.location.reload();
                    }, 1500);
                } else {
                    showNotification('Update failed: ' + (result?.message || 'Unknown error'), 'error');
                    updateBtn.value = originalText;
                    updateBtn.disabled = false;
                }
            }

            function onUpdateError(error) {
                showNotification('Error updating review.', 'error');
                updateBtn.value = originalText;
                updateBtn.disabled = false;
            }

            return false;
        }

        function confirmDeleteAndDelete(event) {
            event.preventDefault();
            
            const reviewId = document.getElementById('<%= hdnEditReviewID.ClientID %>').value;
            
            if (confirm('Are you sure you want to delete this review?')) {
                const userSessionId = '<%= Session["UserSessionID"] %>';
                
                const deleteBtn = document.getElementById('<%= btnDeleteReview.ClientID %>');
                const originalText = deleteBtn.value;
                deleteBtn.value = 'Deleting...';
                deleteBtn.disabled = true;
                
                PageMethods.DeleteReviewAjax(reviewId, userSessionId, onDeleteSuccess, onDeleteError);
                
                function onDeleteSuccess(result) {
                    if (result && result.success) {
                        showNotification('Review deleted successfully!', 'success');
                        setTimeout(() => {
                            closeEditModal();
                            window.location.reload();
                        }, 1500);
                    } else {
                        showNotification('Delete failed: ' + (result?.message || 'Unknown error'), 'error');
                        deleteBtn.value = originalText;
                        deleteBtn.disabled = false;
                    }
                }
                
                function onDeleteError(error) {
                    showNotification('Error deleting review.', 'error');
                    deleteBtn.value = originalText;
                    deleteBtn.disabled = false;
                }
            }
            return false;
        }

        function closeEditModal() {
            document.getElementById('editModal').style.display = 'none';
            return false;
        }

        function deleteReviewDirect(reviewId, buttonElement) {
            if (confirm('Are you sure you want to delete this review?')) {
                const originalHTML = buttonElement.innerHTML;
                buttonElement.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Deleting...';
                buttonElement.disabled = true;

                const userSessionId = '<%= Session["UserSessionID"] %>';
                const reviewCard = document.querySelector('[data-review-id="' + reviewId + '"]');

                if (reviewCard) {
                    reviewCard.style.transition = 'all 0.5s ease';
                    reviewCard.style.opacity = '0.7';
                    reviewCard.style.transform = 'scale(0.95)';
                }

                PageMethods.DeleteReviewAjax(reviewId, userSessionId, onDeleteSuccess, onDeleteError);

                function onDeleteSuccess(result) {
                    if (result && result.success) {
                        if (reviewCard) {
                            reviewCard.style.opacity = '0';
                            reviewCard.style.transform = 'translateX(-100%)';
                            reviewCard.style.height = reviewCard.offsetHeight + 'px';

                            setTimeout(() => {
                                reviewCard.style.height = '0';
                                reviewCard.style.margin = '0';
                                reviewCard.style.padding = '0';
                                reviewCard.style.overflow = 'hidden';

                                setTimeout(() => {
                                    if (reviewCard.parentElement) {
                                        reviewCard.remove();
                                    }

                                    showNotification('Review deleted successfully!', 'success');

                                    setTimeout(() => {
                                        window.location.reload();
                                    }, 1500);

                                }, 500);
                            }, 500);
                        } else {
                            showNotification('Review deleted successfully!', 'success');
                            setTimeout(() => {
                                window.location.reload();
                            }, 1500);
                        }
                    } else {
                        showNotification('Error: ' + (result?.message || 'Delete failed.'), 'error');

                        if (reviewCard) {
                            reviewCard.style.opacity = '1';
                            reviewCard.style.transform = 'scale(1)';
                        }

                        buttonElement.innerHTML = originalHTML;
                        buttonElement.disabled = false;
                    }
                }

                function onDeleteError(error) {
                    showNotification('Error deleting review.', 'error');

                    if (reviewCard) {
                        reviewCard.style.opacity = '1';
                        reviewCard.style.transform = 'scale(1)';
                    }

                    buttonElement.innerHTML = originalHTML;
                    buttonElement.disabled = false;
                }
            }
            return false;
        }

        function showNotification(message, type) {
            const existingNotifications = document.querySelectorAll('.notification');
            existingNotifications.forEach(notification => {
                notification.remove();
            });

            const notification = document.createElement('div');
            notification.className = `notification ${type}`;

            let icon, bgColor, textColor;

            if (type === 'success') {
                icon = 'fa-check-circle';
                bgColor = '#ffb835';
                textColor = '#000000';
            } else if (type === 'error') {
                icon = 'fa-exclamation-circle';
                bgColor = '#dc3545';
                textColor = '#ffffff';
            } else if (type === 'warning') {
                icon = 'fa-exclamation-triangle';
                bgColor = '#ffc107';
                textColor = '#000000';
            } else {
                icon = 'fa-info-circle';
                bgColor = '#17a2b8';
                textColor = '#ffffff';
            }

            notification.innerHTML = `
                <i class="fas ${icon}"></i>
                <span>${message}</span>
                <button onclick="this.parentElement.remove()">&times;</button>
            `;

            notification.style.cssText = `
                position: fixed;
                top: 20px;
                right: 20px;
                padding: 15px 20px;
                background: ${bgColor};
                color: ${textColor};
                border-radius: 5px;
                box-shadow: 0 4px 12px rgba(0,0,0,0.15);
                display: flex;
                align-items: center;
                gap: 10px;
                z-index: 9999;
                animation: slideIn 0.3s ease;
                max-width: 400px;
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                font-weight: 500;
                border: 1px solid rgba(0,0,0,0.1);
            `;

            document.body.appendChild(notification);

            setTimeout(() => {
                if (notification.parentElement) {
                    notification.style.animation = 'slideOut 0.3s ease';
                    setTimeout(() => {
                        if (notification.parentElement) {
                            notification.remove();
                        }
                    }, 300);
                }
            }, 5000);
        }

        window.onclick = function (event) {
            const modal = document.getElementById('editModal');
            if (event.target == modal) {
                closeEditModal();
            }
        }
    </script>
</asp:Content>