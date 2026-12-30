# How to open this project in NetBeans 17/18/19+

## Step 1 — Extract the ZIP
Extract `TrafficDeptNB.zip` somewhere easy, e.g.:
  C:\Projects\TrafficDeptNB\

## Step 2 — Open in NetBeans
1. Open NetBeans
2. Click  File → Open Project
3. Browse to the folder where you extracted the ZIP
4. Click on the  TrafficDeptNB  folder — you should see the NetBeans project icon (orange coffee cup)
5. Click  Open Project

## Step 3 — Add the MySQL JDBC driver
1. Download mysql-connector-j from:
   https://dev.mysql.com/downloads/connector/j/
   (Choose "Platform Independent" → ZIP)
2. Extract and copy the  mysql-connector-j-8.x.x.jar  file into:
   TrafficDeptNB/web/WEB-INF/lib/
3. Back in NetBeans, right-click the project → Properties
4. Go to Libraries → Add JAR/Folder → select the jar you just copied

## Step 4 — Edit the database connection
Open:  src/com/traffic/util/DBConnection.java

Change these lines to match YOUR MySQL server:
  HOST     = "localhost"       ← use localhost if MySQL is on same PC
                                  or the IP address if on another PC
  USER     = "root"
  PASSWORD = "your_password"

## Step 5 — Set the server (if not auto-detected)
1. Right-click project → Properties → Run
2. Under "Server" select your Tomcat instance
3. Context Path should be:  /TrafficDeptNB

## Step 6 — Run
Press the green  Run  button (F6) or right-click project → Run

NetBeans will compile, deploy to Tomcat, and open the browser at:
  http://localhost:8080/TrafficDeptNB/

---

## Project structure (for reference)
TrafficDeptNB/
├── nbproject/              ← NetBeans config (do not delete)
│   ├── project.xml
│   ├── project.properties
│   └── build-impl.xml
├── src/                    ← Java source packages
│   └── com/traffic/
│       ├── util/DBConnection.java     ← EDIT: set your DB host/password
│       ├── model/                     ← Driver, Vehicle, Violation, Fine
│       ├── dao/TrafficDAO.java        ← all SQL queries
│       └── servlet/MainServlet.java   ← URL routing
├── web/                    ← Web content root
│   ├── index.jsp
│   ├── css/style.css
│   ├── views/              ← all JSP pages
│   └── WEB-INF/
│       ├── web.xml
│       └── lib/            ← PUT mysql-connector-j.jar HERE
└── build.xml
