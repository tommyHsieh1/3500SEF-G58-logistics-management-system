package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/track")
public class track extends HttpServlet{
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String tid = request.getParameter("no");
        try{
            Connection con = DBUtil.getConnection();
            PreparedStatement ps = con.prepareStatement("select * from Track where TrackNo=?");
            ps.setString(1, tid);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                String status = rs.getString("Status");
                request.setAttribute("status", status);
                RequestDispatcher rd = request.getRequestDispatcher("track.html");
                rd.forward(request, response);
            }else {
                request.setAttribute(
            "msg",
                "Tracking Number Not Found");
                RequestDispatcher rd = request.getRequestDispatcher("login.html");

                rd.forward(request, response);
            }
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
