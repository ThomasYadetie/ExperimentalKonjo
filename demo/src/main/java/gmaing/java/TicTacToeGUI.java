package gmaing.java;

import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

/**
 * Colorful Tic Tac Toe Game with GUI
 * Features: Gradient backgrounds, rounded buttons, rainbow winning effects,
 * emoji status messages, and smooth animations
 */
public class TicTacToeGUI extends JFrame {
    // Game state variables
    private JButton[][] buttons = new JButton[3][3];  // 3x3 grid of game buttons
    private char currentPlayer = 'X';                 // Current player (X or O)
    private JLabel statusLabel;                       // Shows game status (turn, win, tie)
    private JButton resetButton;                      // Button to start new game
    private boolean gameOver = false;                 // Tracks if game has ended

    /**
     * Constructor - Sets up the main game window and all UI components
     */
    public TicTacToeGUI() {
        // Configure main window properties
        setTitle("🎮 Colorful Tic Tac Toe 🎮");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(450, 550);                    // Set window size
        setLocationRelativeTo(null);          // Center window on screen
        setResizable(false);                  // Prevent window resizing

        // Create main panel with gradient background (pink to light blue)
        JPanel mainPanel = new JPanel() {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                Graphics2D g2d = (Graphics2D) g;
                g2d.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
                // Create gradient from light pink to light blue
                GradientPaint gradient = new GradientPaint(0, 0, new Color(255, 182, 193), getWidth(), getHeight(), new Color(173, 216, 230));
                g2d.setPaint(gradient);
                g2d.fillRect(0, 0, getWidth(), getHeight());
            }
        };
        mainPanel.setLayout(new BorderLayout());  // Use BorderLayout for main organization

        // Create title label with colorful styling and emojis
        JLabel titleLabel = new JLabel("🎮 Tic Tac Toe 🎮", SwingConstants.CENTER);
        titleLabel.setFont(new Font("Comic Sans MS", Font.BOLD, 28));  // Fun, playful font
        titleLabel.setForeground(new Color(75, 0, 130));              // Dark purple color
        titleLabel.setBorder(BorderFactory.createEmptyBorder(25, 0, 25, 0));  // Add padding
        mainPanel.add(titleLabel, BorderLayout.NORTH);  // Place at top of window

        // Create game board panel with gradient background (peach to powder blue)
        JPanel boardPanel = new JPanel() {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                Graphics2D g2d = (Graphics2D) g;
                g2d.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
                // Create gradient from peach to powder blue
                GradientPaint gradient = new GradientPaint(0, 0, new Color(255, 218, 185), getWidth(), getHeight(), new Color(176, 224, 230));
                g2d.setPaint(gradient);
                g2d.fillRect(0, 0, getWidth(), getHeight());
            }
        };
        boardPanel.setLayout(new GridLayout(3, 3, 8, 8));  // 3x3 grid with 8px gaps
        boardPanel.setBorder(BorderFactory.createEmptyBorder(25, 25, 25, 25));  // Add padding around board

        // Initialize the 3x3 grid of game buttons with custom styling
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                // Create custom button with gradient background and rounded corners
                buttons[i][j] = new JButton("") {
                    @Override
                    protected void paintComponent(Graphics g) {
                        Graphics2D g2d = (Graphics2D) g;
                        g2d.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
                        
                        // Create gradient background (white to alice blue)
                        GradientPaint gradient = new GradientPaint(0, 0, new Color(255, 255, 255), getWidth(), getHeight(), new Color(240, 248, 255));
                        g2d.setPaint(gradient);
                        g2d.fillRoundRect(0, 0, getWidth(), getHeight(), 15, 15);  // Rounded rectangle
                        
                        // Draw cornflower blue border
                        g2d.setColor(new Color(100, 149, 237));
                        g2d.setStroke(new BasicStroke(3));
                        g2d.drawRoundRect(2, 2, getWidth()-4, getHeight()-4, 15, 15);
                        
                        // Check if this is a winning cell (for rainbow effect)
                        Boolean isWinning = (Boolean) getClientProperty("winning");
                        if (isWinning != null && isWinning) {
                            // Create rainbow gradient background (red to purple) for winning cells
                            GradientPaint winningGradient = new GradientPaint(0, 0, new Color(255, 0, 0), getWidth(), getHeight(), new Color(148, 0, 211));
                            g2d.setPaint(winningGradient);
                            g2d.fillRoundRect(0, 0, getWidth(), getHeight(), 15, 15);
                            
                            // Draw golden sparkly border for winning cells
                            g2d.setColor(new Color(255, 215, 0));
                            g2d.setStroke(new BasicStroke(4));
                            g2d.drawRoundRect(2, 2, getWidth()-4, getHeight()-4, 15, 15);
                        }
                        
                        // Draw X or O text on the button
                        if (!getText().equals("")) {
                            g2d.setFont(new Font("Comic Sans MS", Font.BOLD, 45));
                            FontMetrics fm = g2d.getFontMetrics();
                            int textX = (getWidth() - fm.stringWidth(getText())) / 2;  // Center horizontally
                            int textY = (getHeight() + fm.getAscent() - fm.getDescent()) / 2;  // Center vertically
                            
                            if (isWinning != null && isWinning) {
                                // Draw yellow glow effect for winning text
                                g2d.setColor(new Color(255, 255, 0, 100));
                                g2d.drawString(getText(), textX-1, textY-1);  // Glow offset
                                g2d.drawString(getText(), textX+1, textY+1);  // Glow offset
                                g2d.setColor(Color.WHITE);  // White text for winning cells
                            } else if (getText().equals("X")) {
                                g2d.setColor(new Color(220, 20, 60));  // Red for X
                            } else {
                                g2d.setColor(new Color(30, 144, 255));  // Blue for O
                            }
                            g2d.drawString(getText(), textX, textY);
                        }
                    }
                };
                buttons[i][j].setFont(new Font("Comic Sans MS", Font.BOLD, 45));
                buttons[i][j].setFocusPainted(false);
                buttons[i][j].setContentAreaFilled(false);
                buttons[i][j].setBorderPainted(false);
                buttons[i][j].setPreferredSize(new Dimension(100, 100));
                
                final int row = i;
                final int col = j;
                buttons[i][j].addActionListener(new ActionListener() {
                    @Override
                    public void actionPerformed(ActionEvent e) {
                        if (!gameOver && buttons[row][col].getText().equals("")) {
                            makeMove(row, col);
                        }
                    }
                });
                
                boardPanel.add(buttons[i][j]);
            }
        }
        mainPanel.add(boardPanel, BorderLayout.CENTER);

        // Create status panel with colorful background
        JPanel statusPanel = new JPanel() {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                Graphics2D g2d = (Graphics2D) g;
                g2d.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
                GradientPaint gradient = new GradientPaint(0, 0, new Color(255, 182, 193), getWidth(), getHeight(), new Color(173, 216, 230));
                g2d.setPaint(gradient);
                g2d.fillRect(0, 0, getWidth(), getHeight());
            }
        };
        statusPanel.setLayout(new BorderLayout());
        statusPanel.setBorder(BorderFactory.createEmptyBorder(15, 25, 25, 25));

        // Status label with colorful styling
        statusLabel = new JLabel("🎯 Player X's turn 🎯", SwingConstants.CENTER);
        statusLabel.setFont(new Font("Comic Sans MS", Font.BOLD, 18));
        statusLabel.setForeground(new Color(75, 0, 130));
        statusPanel.add(statusLabel, BorderLayout.CENTER);

        // Reset button with colorful styling
        resetButton = new JButton("🔄 New Game 🔄") {
            @Override
            protected void paintComponent(Graphics g) {
                Graphics2D g2d = (Graphics2D) g;
                g2d.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
                
                // Create gradient background
                GradientPaint gradient = new GradientPaint(0, 0, new Color(255, 105, 180), getWidth(), getHeight(), new Color(138, 43, 226));
                g2d.setPaint(gradient);
                g2d.fillRoundRect(0, 0, getWidth(), getHeight(), 20, 20);
                
                // Draw border
                g2d.setColor(new Color(255, 255, 255));
                g2d.setStroke(new BasicStroke(2));
                g2d.drawRoundRect(1, 1, getWidth()-2, getHeight()-2, 20, 20);
                
                // Draw text
                g2d.setFont(new Font("Comic Sans MS", Font.BOLD, 16));
                g2d.setColor(Color.WHITE);
                FontMetrics fm = g2d.getFontMetrics();
                int textX = (getWidth() - fm.stringWidth(getText())) / 2;
                int textY = (getHeight() + fm.getAscent() - fm.getDescent()) / 2;
                g2d.drawString(getText(), textX, textY);
            }
        };
        resetButton.setFont(new Font("Comic Sans MS", Font.BOLD, 16));
        resetButton.setFocusPainted(false);
        resetButton.setContentAreaFilled(false);
        resetButton.setBorderPainted(false);
        resetButton.setPreferredSize(new Dimension(150, 40));
        resetButton.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                resetGame();
            }
        });
        
        JPanel buttonPanel = new JPanel() {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                Graphics2D g2d = (Graphics2D) g;
                g2d.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
                GradientPaint gradient = new GradientPaint(0, 0, new Color(255, 182, 193), getWidth(), getHeight(), new Color(173, 216, 230));
                g2d.setPaint(gradient);
                g2d.fillRect(0, 0, getWidth(), getHeight());
            }
        };
        buttonPanel.add(resetButton);
        statusPanel.add(buttonPanel, BorderLayout.SOUTH);

        mainPanel.add(statusPanel, BorderLayout.SOUTH);

        add(mainPanel);
    }

    /**
     * Handles a player's move on the board
     * @param row Row index of the move
     * @param col Column index of the move
     */
    private void makeMove(int row, int col) {
        // Place the current player's mark (X or O) on the selected cell
        buttons[row][col].setText(String.valueOf(currentPlayer));
        buttons[row][col].repaint(); // Repaint to show the new move

        // Check if this move resulted in a win
        if (checkWin(row, col)) {
            gameOver = true;
            statusLabel.setText("🎉 Player " + currentPlayer + " wins! 🎉");
            statusLabel.setForeground(new Color(34, 139, 34));  // Green for win
            highlightWinningCells();  // Apply rainbow effect to winning cells
        } else if (isBoardFull()) {
            // Check if the board is full (tie game)
            gameOver = true;
            statusLabel.setText("🤝 It's a tie! 🤝");
            statusLabel.setForeground(new Color(255, 140, 0));  // Orange for tie
        } else {
            // Game continues - switch to next player
            switchPlayer();
            statusLabel.setText("🎯 Player " + currentPlayer + "'s turn 🎯");
        }
    }

    /**
     * Checks if the current player has won after making a move
     * @param row Row index of the last move
     * @param col Column index of the last move
     * @return true if the current player has won, false otherwise
     */
    private boolean checkWin(int row, int col) {
        // Check if the entire row contains the current player's mark
        if (buttons[row][0].getText().equals(String.valueOf(currentPlayer)) &&
            buttons[row][1].getText().equals(String.valueOf(currentPlayer)) &&
            buttons[row][2].getText().equals(String.valueOf(currentPlayer))) {
            return true;
        }

        // Check if the entire column contains the current player's mark
        if (buttons[0][col].getText().equals(String.valueOf(currentPlayer)) &&
            buttons[1][col].getText().equals(String.valueOf(currentPlayer)) &&
            buttons[2][col].getText().equals(String.valueOf(currentPlayer))) {
            return true;
        }

        // Check main diagonal (top-left to bottom-right) if the move was on this diagonal
        if (row == col && 
            buttons[0][0].getText().equals(String.valueOf(currentPlayer)) &&
            buttons[1][1].getText().equals(String.valueOf(currentPlayer)) &&
            buttons[2][2].getText().equals(String.valueOf(currentPlayer))) {
            return true;
        }

        // Check anti-diagonal (top-right to bottom-left) if the move was on this diagonal
        if (row + col == 2 &&
            buttons[0][2].getText().equals(String.valueOf(currentPlayer)) &&
            buttons[1][1].getText().equals(String.valueOf(currentPlayer)) &&
            buttons[2][0].getText().equals(String.valueOf(currentPlayer))) {
            return true;
        }

        return false;  // No win condition met
    }

    /**
     * Applies rainbow highlighting effect to winning cells
     * Uses client properties to mark winning cells for special rendering
     */
    private void highlightWinningCells() {
        // Loop through all cells and mark winning ones with rainbow effect
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                if (buttons[i][j].getText().equals(String.valueOf(currentPlayer))) {
                    // Mark this button as a winning cell using client property
                    buttons[i][j].putClientProperty("winning", true);
                    buttons[i][j].repaint();  // Trigger repaint to show rainbow effect
                }
            }
        }
    }

    /**
     * Checks if the game board is completely full (tie game)
     * @return true if all cells are occupied, false otherwise
     */
    private boolean isBoardFull() {
        // Check every cell on the board
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                if (buttons[i][j].getText().equals("")) {
                    return false;  // Found an empty cell, board is not full
                }
            }
        }
        return true;  // All cells are occupied
    }

    /**
     * Switches the current player from X to O or vice versa
     */
    private void switchPlayer() {
        currentPlayer = (currentPlayer == 'X') ? 'O' : 'X';  // Toggle between X and O
    }

    /**
     * Resets the game to initial state for a new game
     * Clears all cells, resets player to X, and updates status
     */
    private void resetGame() {
        currentPlayer = 'X';  // Reset to player X
        gameOver = false;     // Reset game state
        
        // Clear all buttons and remove winning state
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                buttons[i][j].setText("");  // Clear the cell
                buttons[i][j].putClientProperty("winning", false);  // Remove rainbow effect
                buttons[i][j].repaint();  // Update visual appearance
            }
        }
        
        // Reset status display
        statusLabel.setText("🎯 Player X's turn 🎯");
        statusLabel.setForeground(new Color(75, 0, 130));  // Dark purple color
        
        // Refresh the entire game board
        revalidate();
        repaint();
    }

    /**
     * Main method to launch the Tic Tac Toe game
     * Uses SwingUtilities.invokeLater to ensure thread safety
     */
    public static void main(String[] args) {
        SwingUtilities.invokeLater(new Runnable() {
            @Override
            public void run() {
                new TicTacToeGUI().setVisible(true);  // Create and display the game window
            }
        });
    }
}
