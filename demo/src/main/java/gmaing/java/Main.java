package gmaing.java;

import java.util.Scanner;

public class Main {
    private static char[][] board = new char[3][3];
    private static char currentPlayer = 'X';
    private static Scanner scanner = new Scanner(System.in);

    public static void main(String[] args) {
        System.out.println("Welcome to Tic Tac Toe!");
        System.out.println("Player 1: X, Player 2: O");
        System.out.println("Enter positions (1-9) to make your move:");
        System.out.println();
        
        initializeBoard();
        printBoard();
        
        while (true) {
            makeMove();
            printBoard();
            
            if (checkWin()) {
                System.out.println("Player " + currentPlayer + " wins!");
                break;
            }
            
            if (isBoardFull()) {
                System.out.println("It's a tie!");
                break;
            }
            
            switchPlayer();
        }
        
        scanner.close();
    }
    
    private static void initializeBoard() {
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                board[i][j] = ' ';
            }
        }
    }
    
    private static void printBoard() {
        System.out.println("-------------");
        for (int i = 0; i < 3; i++) {
            System.out.print("| ");
            for (int j = 0; j < 3; j++) {
                System.out.print(board[i][j] + " | ");
            }
            System.out.println();
            System.out.println("-------------");
        }
        System.out.println();
    }
    
    private static void makeMove() {
        while (true) {
            System.out.print("Player " + currentPlayer + ", enter your move (1-9): ");
            int position = scanner.nextInt();
            
            if (position < 1 || position > 9) {
                System.out.println("Invalid position! Please enter a number between 1-9.");
                continue;
            }
            
            int row = (position - 1) / 3;
            int col = (position - 1) % 3;
            
            if (board[row][col] != ' ') {
                System.out.println("Position already taken! Choose another position.");
                continue;
            }
            
            board[row][col] = currentPlayer;
            break;
        }
    }
    
    private static boolean checkWin() {
        // Check rows
        for (int i = 0; i < 3; i++) {
            if (board[i][0] == currentPlayer && board[i][1] == currentPlayer && board[i][2] == currentPlayer) {
                return true;
            }
        }
        
        // Check columns
        for (int j = 0; j < 3; j++) {
            if (board[0][j] == currentPlayer && board[1][j] == currentPlayer && board[2][j] == currentPlayer) {
                return true;
            }
        }
        
        // Check diagonals
        if (board[0][0] == currentPlayer && board[1][1] == currentPlayer && board[2][2] == currentPlayer) {
            return true;
        }
        
        if (board[0][2] == currentPlayer && board[1][1] == currentPlayer && board[2][0] == currentPlayer) {
            return true;
        }
        
        return false;
    }
    
    private static boolean isBoardFull() {
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                if (board[i][j] == ' ') {
                    return false;
                }
            }
        }
        return true;
    }
    
    private static void switchPlayer() {
        currentPlayer = (currentPlayer == 'X') ? 'O' : 'X';
    }
}