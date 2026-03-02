import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class AllElementsInTwoBinarySearchTrees {
    public static void main(String[] args) {
        // root1 = [2,1,4], root2 = [1,0,3]
        TreeNode data = new TreeNode(2);
        data.left = new TreeNode(1);
        data.right = new TreeNode(4);
        TreeNode data2 = new TreeNode(1);
        data2.left = new TreeNode(0);
        data2 .right = new TreeNode(3);
        for (Integer d : getAllElements(data, data2)) {
            System.out.println(d);
        }
    }
    public static List<Integer> getAllElements(TreeNode root1, TreeNode root2) {
        List<Integer> retValue = new ArrayList<>();

        getElements(root1,retValue);
        getElements(root2, retValue);
        Collections.sort(retValue);
        return retValue;
    }
    public static void getElements(TreeNode root1, List<Integer> retValue) {
        if(root1 == null) {
            return ;
        }
        getElements(root1.left, retValue);
        retValue.add(root1.val);
        getElements(root1.right, retValue);

    }
}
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