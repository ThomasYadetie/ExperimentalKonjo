
class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;
    TreeNode() {}
    TreeNode(int val) { this.val = val; }
    TreeNode(int val, TreeNode left, TreeNode right) {
        this.val = val;
        this.left = left;
        this.right = right;
    }
}

public class RangeSumBTS {
    public static void main(String[] args) {
        TreeNode tree = new TreeNode(10);
        TreeNode treePointer = tree;
        treePointer.left = new TreeNode(5);
        treePointer.right = new TreeNode(15);
        treePointer = treePointer.left;
        treePointer.left = new TreeNode(3);
        treePointer.right = new TreeNode(7);
        treePointer = tree;
        treePointer = treePointer.right;
        treePointer.right = new TreeNode(18);

        System.out.println(rangeSumBST(tree, 7, 15));

    }
    public static int rangeSumBST(TreeNode root, int low, int high) {
        int retVal = 0;
        if(root == null){
            return 0;
        }
        if(root.val <= high && root.val >= low)
        {
            retVal = retVal + root.val;
            retVal =  retVal + rangeSumBST(root.left, low, high);
            retVal =  retVal + rangeSumBST(root.right ,low, high);
        }
        if(root.val > high) {
            retVal =  retVal + rangeSumBST(root.left, low, high);      
        }

        if(root.val < low) {
            retVal =  retVal + rangeSumBST(root.right ,low, high);
        }
        return retVal;
    }
}