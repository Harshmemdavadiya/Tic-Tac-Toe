<%@ page import="java.util.Arrays" %>
<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String[] board = (String[]) session.getAttribute("board");
    if (board == null) {
        board = new String[9];
        Arrays.fill(board, "");
        session.setAttribute("board", board);
        session.setAttribute("currentPlayer", "X");
        session.setAttribute("gameOver", false);
        session.setAttribute("winner", "");
        session.setAttribute("playerX", "Player X");
        session.setAttribute("playerO", "Player O");
    }

    boolean gameOver = (Boolean) session.getAttribute("gameOver");
    String winner = (String) session.getAttribute("winner");
    String currentPlayer = (String) session.getAttribute("currentPlayer");
    String playerX = (String) session.getAttribute("playerX");
    String playerO = (String) session.getAttribute("playerO");

    if (request.getParameter("playerXName") != null && request.getParameter("playerOName") != null) {
        String newPlayerX = request.getParameter("playerXName").trim();
        String newPlayerO = request.getParameter("playerOName").trim();
        if (!gameOver && Arrays.stream(board).allMatch(cell -> cell.equals(""))) {
            if (!newPlayerX.isEmpty()) playerX = newPlayerX;
            if (!newPlayerO.isEmpty()) playerO = newPlayerO;
            session.setAttribute("playerX", playerX);
            session.setAttribute("playerO", playerO);
        }
    }

    if (request.getParameter("reset") != null) {
        Arrays.fill(board, "");
        session.setAttribute("board", board);
        session.setAttribute("currentPlayer", "X");
        session.setAttribute("gameOver", false);
        session.setAttribute("winner", "");
        gameOver = false;
        winner = "";
        currentPlayer = "X";
    }

    if (!gameOver && request.getParameter("move") != null) {
        int pos = Integer.parseInt(request.getParameter("move"));
        if (pos >= 0 && pos < 9 && board[pos].equals("")) {
            board[pos] = currentPlayer;
            int[][] winPositions = {
                    {0,1,2}, {3,4,5}, {6,7,8},
                    {0,3,6}, {1,4,7}, {2,5,8},
                    {0,4,8}, {2,4,6}
            };
            boolean won = false;
            for (int[] line : winPositions) {
                if (board[line[0]].equals(currentPlayer) &&
                        board[line[1]].equals(currentPlayer) &&
                        board[line[2]].equals(currentPlayer)) {
                    won = true;
                    break;
                }
            }
            if (won) {
                winner = currentPlayer;
                session.setAttribute("winner", winner);
                session.setAttribute("gameOver", true);
                gameOver = true;
            } else {
                boolean draw = Arrays.stream(board).noneMatch(cell -> cell.equals(""));
                if (draw) {
                    winner = "Draw";
                    session.setAttribute("winner", winner);
                    session.setAttribute("gameOver", true);
                    gameOver = true;
                } else {
                    currentPlayer = currentPlayer.equals("X") ? "O" : "X";
                    session.setAttribute("currentPlayer", currentPlayer);
                }
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <title>Tic Tac Toe Game</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            padding: 20px;
            font-family: 'Segoe UI', Tahoma, sans-serif;
            background: linear-gradient(135deg, #667eea, #764ba2);
            display: flex;
            flex-direction: column;
            align-items: center;
            color: white;
        }
        h1 {
            font-size: 2.5rem;
            margin-bottom: 10px;
        }
        form {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 20px;
            width: 100%;
            max-width: 400px;
        }
        .player-inputs {
            display: flex;
            gap: 15px;
            width: 100%;
            justify-content: space-between;
        }
        .player-inputs label {
            display: flex;
            flex-direction: column;
            font-weight: bold;
            flex: 1;
        }
        .player-inputs input {
            padding: 8px;
            border-radius: 8px;
            border: none;
            font-size: 1rem;
            text-align: center;
        }
        .board {
            display: grid;
            grid-template-columns: repeat(3, 100px);
            grid-template-rows: repeat(3, 100px);
            gap: 10px;
        }
        .board button, .cell {
            font-size: 2rem;
            font-weight: bold;
            color: white;
            background: linear-gradient(145deg, #5a67d8, #3c366b);
            border: none;
            border-radius: 10px;
            box-shadow: 2px 2px 10px #00000050;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .board button:hover:not(:disabled) {
            background: #7b85e8;
            cursor: pointer;
        }
        .board button:disabled {
            background: #333;
        }
        .reset {
            background: #f87171;
            padding: 10px 25px;
            border: none;
            border-radius: 20px;
            color: white;
            font-size: 1rem;
            font-weight: bold;
            cursor: pointer;
        }
        .reset:hover {
            background: #dc2626;
        }
        .game-info {
            font-size: 1.3rem;
            margin: 10px 0;
            text-align: center;
        }
    </style>
</head>
<body>
<h1>Tic Tac Toe</h1>

<div class="game-info">
    <%
        if (gameOver) {
            if ("Draw".equals(winner)) {
                System.out.print("It's a Draw!");
            } else {
                String name = winner.equals("X") ? playerX : playerO;
                System.out.print(name + " (" + winner + ") Wins!");
            }
        } else {
            String name = currentPlayer.equals("X") ? playerX : playerO;
            System.out.print("Current Turn: " + name + " (" + currentPlayer + ")");
        }
    %>
</div>

<form method="post" action="ticTacToe.jsp">
    <div class="player-inputs">
        <label>Player X:
            <input type="text" name="playerXName" value="<%= playerX %>" <%= (!gameOver && Arrays.stream(board).allMatch(c -> c.equals(""))) ? "" : "readonly" %> />
        </label>
        <label>Player O:
            <input type="text" name="playerOName" value="<%= playerO %>" <%= (!gameOver && Arrays.stream(board).allMatch(c -> c.equals(""))) ? "" : "readonly" %> />
        </label>
    </div>

    <div class="board">
        <%
            for (int i = 0; i < 9; i++) {
                if (board[i].equals("") && !gameOver) {
        %>
        <button type="submit" name="move" value="<%= i %>">&nbsp;</button>
        <%
        } else {
        %>
        <div class="cell"><%= board[i].isEmpty() ? "&nbsp;" : board[i] %></div>
        <%
                }
            }
        %>
    </div>
    <button type="submit" name="reset" value="true" class="reset">Reset Game</button>
</form>

<%-- SweetAlert popup for game over --%>
<%
    if (gameOver) {
        if ("Draw".equals(winner)) {
%>
<script>
    Swal.fire({
        title: 'It\'s a Draw!',
        icon: 'info',
        confirmButtonText: 'OK',
        background: '#1e293b',
        color: '#fff'
    });
</script>
<%
} else {
    String winName = winner.equals("X") ? playerX : playerO;
%>
<script>
    Swal.fire({
        title: '🎉 <%= winName %> Wins!',
        text: 'Player <%= winner %> is the winner!',
        icon: 'success',
        confirmButtonText: 'Play Again',
        background: '#1e293b',
        color: '#fff'
    });
</script>
<%
        }
    }
%>
</body>
</html>
