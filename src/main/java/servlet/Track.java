package servlet;

import java.util.List;
import java.util.ArrayList;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.Tracking;

@WebServlet("/track")
public class Track extends HttpServlet{
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        String tid = request.getParameter("no");
        try{
            Connection con = DBUtil.getConnection();
            PreparedStatement ps = con.prepareStatement("select * from v_shipment_track where tracking_no=? ORDER BY event_at DESC LIMIT 1;");
            ps.setString(1, tid);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                response.getWriter().println(rs.getString("sender_name"));
                Timestamp deliveryDate = rs.getTimestamp("delivery_date");
                Timestamp shipDate = rs.getTimestamp("ship_date");
                Timestamp receivedAt = rs.getTimestamp("received_at");
                if(deliveryDate != null){
                    request.setAttribute("deliveryDate", deliveryDate.toLocalDateTime());
                }
                if(shipDate != null){
                    request.setAttribute("shipDate", shipDate.toLocalDateTime());
                }
                if(receivedAt != null){
                    request.setAttribute("receivedAt", receivedAt.toLocalDateTime());
                }
                request.setAttribute("tracking_no", rs.getString("tracking_no"));
                request.setAttribute("pieces", rs.getInt("pieces"));
                request.setAttribute("weightKg", rs.getBigDecimal("weight_kg"));
                request.setAttribute("note",rs.getString("note"));
                request.setAttribute("status", rs.getString("status"));
                request.setAttribute("senderName", rs.getString("sender_name"));
                request.setAttribute("signNote", rs.getString("sign_note"));
                RequestDispatcher rd = request.getRequestDispatcher("track.jsp");
                rd.forward(request, response);
            }else {
                request.setAttribute(
            "msg",
                "Tracking Number Not Found");
                RequestDispatcher rd = request.getRequestDispatcher("track.jsp");

                rd.forward(request, response);
            }
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
