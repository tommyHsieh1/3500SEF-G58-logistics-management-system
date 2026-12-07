package servlet;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBUtil {
    public static Connection getConnection()
        throws Exception {
            String dbname = System.getenv("DB_NAME");
            String dbuser = System.getenv("DB_USER");
            String dbpassword = System.getenv("DB_PASSWORD");

        Class.forName(
            "com.mysql.cj.jdbc.Driver");

        String url = dbname + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&useUnicode=true&characterEncoding=UTF-8";

        System.out.println(url);
        return DriverManager.getConnection(
            url,
            dbuser,
            dbpassword);
    }
}
