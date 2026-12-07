package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.CargoBean;
import model.User;
import model.Receive;

@WebServlet("/showreceive")
public class Showreceive extends HttpServlet{
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String tid = request.getParameter("trackingNo");
        try{
            Connection con = DBUtil.getConnection();
            HttpSession session = request.getSession(false);
            User userBean =(User) session.getAttribute("userBean");
            String userId = userBean.getUserID();
            PreparedStatement ps = con.prepareStatement("select * from transporter where user_id=?");
            ps.setString(1, userId);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                String tr_id = rs.getString("transporter_id");
                PreparedStatement ps3 = con.prepareStatement("select * from shipment_event where status='RECEIVED' and operator_id=?");
                ps3.setString(1, tr_id);;
                ResultSet rs3 = ps3.executeQuery();
                List<Receive> receives = new ArrayList<>();
                while(rs3.next()){
                    Receive receive =new Receive();
                    receive.setEventAt(rs3.getTimestamp("event_at").toLocalDateTime());
                    receive.setTrackingNo(rs3.getString("tracking_no"));
                    receive.setStatus(rs3.getString("status"));
                    receive.setRemark(rs3.getString("remark"));
                    receives.add(receive);
                }
                request.setAttribute("receives", receives);
            }else {
                request.setAttribute(
            "msg",
                "Tracking Number Not Found");
                RequestDispatcher rd = request.getRequestDispatcher("/b/receive.jsp");

                rd.forward(request, response);
            }
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
