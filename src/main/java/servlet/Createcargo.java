package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.math.BigDecimal;

import model.User;

@WebServlet("/createcargo")
public class Createcargo extends HttpServlet{
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String receiver_name = request.getParameter("receiverName");
        String receiver_phone = request.getParameter("receiverPhone");
        String receiver_city = request.getParameter("destCity");
        String receiver_address = request.getParameter("address");
        String pieces = request.getParameter("pieces");
        String weight = request.getParameter("weightKg");
        String remark = request.getParameter("note");
        String trackingNo = "HK" + System.currentTimeMillis();
        try{
            Connection con = DBUtil.getConnection();
            HttpSession session = request.getSession(false);
            User userBean =(User) session.getAttribute("userBean");
            String userId = userBean.getUserID();
            PreparedStatement check = con.prepareStatement("select * from supplier where user_id=?");
            check.setString(1, userId);
            ResultSet rs = check.executeQuery();
            rs.next();
            String sp_id = rs.getString("supplier_id");
            String sendername = rs.getString("supplier_name");
            PreparedStatement ps = con.prepareStatement("INSERT INTO shipment (supplier_id, sender_name, receiver_name, receiver_phone, dest_city, address, pieces, weight_kg, note, tracking_no, ship_date)"
                                                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())");
            ps.setInt(1, Integer.parseInt(sp_id));
            ps.setString(2, sendername);
            ps.setString(3, receiver_name);
            ps.setString(4, receiver_phone);
            ps.setString(5, receiver_city);
            ps.setString(6, receiver_address);
            ps.setInt(7, Integer.parseInt(pieces));
            ps.setBigDecimal(8, new BigDecimal(weight));
            ps.setString(9, remark);
            ps.setString(10, trackingNo);
            ps.executeUpdate();
            response.sendRedirect("/a/senderList.jsp");
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
