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

@WebServlet("/createcargo")
public class Createcargo extends HttpServlet{
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String receiver_name = request.getParameter("receiverName");
        String receiver_phone = request.getParameter("receiverPhone");
        String receiver_addr = request.getParameter("destCity " + "address");
        String remark = request.getParameter("note");
        try{
            Connection con = DBUtil.getConnection();
            PreparedStatement ps = con.prepareStatement("INSERT INTO orders (receiver_name, receiver_phone, receiver_addr, remark)"
                                                        + "VALUES (?,?,?,?)");
            ps.setString(1, receiver_name);
            ps.setString(2, receiver_phone);
            ps.setString(3, receiver_addr);
            ps.setString(4, remark);
            ps.executeUpdate();

            PreparedStatement ps2 = con.prepareStatement("INSERT INTO shipment (receiver_name, receiver_phone, receiver_addr, remark)"
                                                        + "VALUES (?,?,?,?)");
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
