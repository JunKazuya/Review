using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.Script.Services;

namespace Review
{
    public partial class review : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetExpires(DateTime.UtcNow.AddMinutes(-1));
            Response.Cache.SetNoStore();

            if (!IsPostBack)
            {
                if (Session["UserSessionID"] == null)
                {
                    Session["UserSessionID"] = Guid.NewGuid().ToString();
                }

                LoadReviews();
                CalculateReviewStats();
            }
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetReviewData(int reviewId)
        {
            try
            {
                string connectionString = GetConnectionStringStatic();

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    string query = @"SELECT ReviewID, CustomerName, Email, Rating, Comment
                                    FROM Reviews 
                                    WHERE ReviewID = @ReviewID";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@ReviewID", reviewId);
                        con.Open();
                        SqlDataReader reader = cmd.ExecuteReader();

                        if (reader.Read())
                        {
                            var reviewData = new
                            {
                                ReviewID = reader["ReviewID"],
                                CustomerName = reader["CustomerName"].ToString(),
                                Email = reader["Email"] != DBNull.Value ? reader["Email"].ToString() : "",
                                Rating = Convert.ToInt32(reader["Rating"]),
                                Comment = reader["Comment"].ToString()
                            };
                            con.Close();
                            return reviewData;
                        }
                        con.Close();
                    }
                }
            }
            catch (Exception ex)
            {
                return new { error = ex.Message };
            }

            return new { error = "Review not found" };
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object UpdateReview(int reviewId, string name, string email, int rating, string comment)
        {
            try
            {
                string userSessionID = HttpContext.Current.Session["UserSessionID"]?.ToString();
                if (string.IsNullOrEmpty(userSessionID))
                {
                    return new { success = false, message = "Session expired." };
                }

                string connectionString = GetConnectionStringStatic();

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    string query = @"UPDATE Reviews 
                                    SET CustomerName = @Name, 
                                        Email = @Email, 
                                        Rating = @Rating, 
                                        Comment = @Comment,
                                        ReviewDate = GETDATE()
                                    WHERE ReviewID = @ReviewID AND UserSessionID = @UserSessionID";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@ReviewID", reviewId);
                        cmd.Parameters.AddWithValue("@Name", name.Trim());
                        cmd.Parameters.AddWithValue("@Email", string.IsNullOrEmpty(email) ?
                            DBNull.Value : (object)email.Trim());
                        cmd.Parameters.AddWithValue("@Rating", rating);
                        cmd.Parameters.AddWithValue("@Comment", comment.Trim());
                        cmd.Parameters.AddWithValue("@UserSessionID", userSessionID);

                        con.Open();
                        int rows = cmd.ExecuteNonQuery();
                        con.Close();

                        if (rows > 0)
                        {
                            return new
                            {
                                success = true,
                                message = "Review updated successfully!"
                            };
                        }
                        else
                        {
                            return new
                            {
                                success = false,
                                message = "Review not found or no permission."
                            };
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object SubmitReview(string name, string email, int rating, string comment)
        {
            try
            {
                string userSessionID = HttpContext.Current.Session["UserSessionID"]?.ToString();
                if (string.IsNullOrEmpty(userSessionID))
                {
                    userSessionID = Guid.NewGuid().ToString();
                    HttpContext.Current.Session["UserSessionID"] = userSessionID;
                }

                string connectionString = GetConnectionStringStatic();

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    string query = @"INSERT INTO Reviews (CustomerName, Email, Rating, Comment, CanEdit, UserSessionID, ReviewDate) 
                                    VALUES (@Name, @Email, @Rating, @Comment, 1, @UserSessionID, GETDATE());
                                    SELECT SCOPE_IDENTITY();";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@Name", name.Trim());
                        cmd.Parameters.AddWithValue("@Email", string.IsNullOrEmpty(email) ?
                            DBNull.Value : (object)email.Trim());
                        cmd.Parameters.AddWithValue("@Rating", rating);
                        cmd.Parameters.AddWithValue("@Comment", comment.Trim());
                        cmd.Parameters.AddWithValue("@UserSessionID", userSessionID);

                        con.Open();
                        int newId = Convert.ToInt32(cmd.ExecuteScalar());
                        con.Close();

                        return new
                        {
                            success = true,
                            message = "Review submitted successfully!",
                            reviewId = newId
                        };
                    }
                }
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object DeleteReviewAjax(int reviewId, string userSessionId)
        {
            try
            {
                string connectionString = GetConnectionStringStatic();

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    string query = @"DELETE FROM Reviews WHERE ReviewID = @ReviewID AND UserSessionID = @UserSessionID";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@ReviewID", reviewId);
                        cmd.Parameters.AddWithValue("@UserSessionID", userSessionId);

                        con.Open();
                        int rows = cmd.ExecuteNonQuery();
                        con.Close();

                        return new
                        {
                            success = rows > 0,
                            message = rows > 0 ? "Deleted" : "No permission"
                        };
                    }
                }
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        private static string GetConnectionStringStatic()
        {
            return ConfigurationManager.ConnectionStrings["DefaultConnection"]?.ConnectionString ??
                   "Server=(localdb)\\MSSQLLocalDB;Database=FlipBurgerReviewDB;Integrated Security=true;";
        }

        private string GetConnectionString()
        {
            return ConfigurationManager.ConnectionStrings["DefaultConnection"]?.ConnectionString ??
                   "Server=(localdb)\\MSSQLLocalDB;Database=FlipBurgerReviewDB;Integrated Security=true;";
        }

        private void LoadReviews()
        {
            try
            {
                string userSessionID = Session["UserSessionID"].ToString();

                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    string query = @"SELECT ReviewID, CustomerName, Email, Rating, Comment, ReviewDate, 
                                           CASE WHEN UserSessionID = @UserSessionID THEN 1 ELSE 0 END as IsOwner
                                    FROM Reviews 
                                    WHERE CanEdit = 1
                                    ORDER BY ReviewDate DESC";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@UserSessionID", userSessionID);

                        SqlDataAdapter da = new SqlDataAdapter(cmd);
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        rptReviews.DataSource = dt;
                        rptReviews.DataBind();
                        lblNoReviews.Visible = dt.Rows.Count == 0;
                    }
                }
            }
            catch (Exception ex)
            {
                lblNoReviews.Text = "Error loading reviews: " + ex.Message;
                lblNoReviews.Visible = true;
            }
        }

        protected void rptReviews_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
            {
                DataRowView row = (DataRowView)e.Item.DataItem;
                int rating = Convert.ToInt32(row["Rating"]);
                bool isOwner = Convert.ToBoolean(row["IsOwner"]);
                int reviewId = Convert.ToInt32(row["ReviewID"]);

                string controlName = (e.Item.ItemType == ListItemType.AlternatingItem) ? "Literal1" : "litStars";
                Literal litStars = (Literal)e.Item.FindControl(controlName);
                if (litStars != null)
                {
                    litStars.Text = GetStarRating(rating);
                }

                string btnEditName = (e.Item.ItemType == ListItemType.AlternatingItem) ? "Button1" : "btnEdit";
                string btnDeleteName = (e.Item.ItemType == ListItemType.AlternatingItem) ? "Button2" : "btnDelete";

                Button btnEdit = (Button)e.Item.FindControl(btnEditName);
                Button btnDelete = (Button)e.Item.FindControl(btnDeleteName);

                if (btnEdit != null && btnDelete != null)
                {
                    if (isOwner)
                    {
                        btnEdit.Visible = true;
                        btnDelete.Visible = true;

                        btnEdit.Attributes["onclick"] = $"editReview({reviewId}); return false;";
                        btnDelete.Attributes["onclick"] = $"deleteReviewDirect({reviewId}, this); return false;";
                    }
                    else
                    {
                        btnEdit.Visible = false;
                        btnDelete.Visible = false;
                    }
                }
            }
        }

        private string GetStarRating(int rating)
        {
            string stars = "";
            for (int i = 1; i <= 5; i++)
            {
                stars += (i <= rating) ? "<i class='fas fa-star'></i>" : "<i class='far fa-star'></i>";
            }
            return stars;
        }

        private void CalculateReviewStats()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    string query = @"SELECT 
                                    COUNT(*) as TotalReviews,
                                    ISNULL(AVG(CAST(Rating as DECIMAL(10,2))), 0) as AverageRating
                                    FROM Reviews 
                                    WHERE CanEdit = 1";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        con.Open();
                        SqlDataReader reader = cmd.ExecuteReader();

                        if (reader.Read())
                        {
                            int totalReviews = Convert.ToInt32(reader["TotalReviews"]);
                            decimal averageRating = reader["AverageRating"] != DBNull.Value ?
                                Convert.ToDecimal(reader["AverageRating"]) : 0;

                            litTotalReviews.Text = totalReviews.ToString();
                            litAverageRating.Text = averageRating.ToString("0.0");
                            litAverageRatingStars.Text = GetAverageRatingStars(averageRating);
                        }
                        reader.Close();
                    }

                    string distributionQuery = @"SELECT 
                                               Rating,
                                               COUNT(*) as Count,
                                               CAST(COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM Reviews WHERE CanEdit = 1), 0) as DECIMAL(5,1)) as Percentage
                                               FROM Reviews 
                                               WHERE CanEdit = 1
                                               GROUP BY Rating
                                               ORDER BY Rating DESC";

                    using (SqlCommand distCmd = new SqlCommand(distributionQuery, con))
                    {
                        SqlDataAdapter da = new SqlDataAdapter(distCmd);
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        rptRatingDistribution.DataSource = dt;
                        rptRatingDistribution.DataBind();
                    }

                    con.Close();
                }
            }
            catch (Exception ex)
            {
                litTotalReviews.Text = "0";
                litAverageRating.Text = "0.0";
                litAverageRatingStars.Text = GetAverageRatingStars(0);
            }
        }

        private string GetAverageRatingStars(decimal rating)
        {
            string stars = "";
            int fullStars = (int)rating;
            bool hasHalfStar = (rating % 1) >= 0.5m;

            for (int i = 1; i <= 5; i++)
            {
                if (i <= fullStars)
                    stars += "<i class='fas fa-star'></i>";
                else if (i == fullStars + 1 && hasHalfStar)
                    stars += "<i class='fas fa-star-half-alt'></i>";
                else
                    stars += "<i class='far fa-star'></i>";
            }
            return stars;
        }

        public string FormatDate(object date)
        {
            if (date == DBNull.Value || date == null)
                return string.Empty;

            try
            {
                return Convert.ToDateTime(date).ToString("MMM dd, yyyy");
            }
            catch
            {
                return string.Empty;
            }
        }
    }
}