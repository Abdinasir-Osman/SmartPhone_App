# Backend Fix for User Deletion Issue

## Problem
User deletion fails with foreign key constraint error when user has existing orders.

## Current Backend Code Issue
```python
@router.delete("/delete-user/{user_id}")
def delete_user(user_id: int, db: Session = Depends(get_db), current_user: User = Depends(role_checker(["superadmin"]))):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    if user.role not in ["user", "admin"]:
        raise HTTPException(status_code=403, detail="Only Admin or SuperAdmin can be deleted")
    
    db.delete(user)  # This fails if user has orders
    db.commit()
    return {"success": True, "message": f"{user.full_name} deleted successfully"}
```

## Solution 1: Cascade Delete (Recommended)
Update your database model to include cascade delete:

```python
# In your User model
class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    # ... other fields
    
    # Add cascade delete to orders relationship
    orders = relationship("Order", back_populates="user", cascade="all, delete-orphan")
```

## Solution 2: Manual Order Deletion
Update the delete_user function to manually delete orders first:

```python
@router.delete("/delete-user/{user_id}")
def delete_user(user_id: int, db: Session = Depends(get_db), current_user: User = Depends(role_checker(["superadmin"]))):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    if user.role not in ["user", "admin"]:
        raise HTTPException(status_code=403, detail="Only Admin or SuperAdmin can be deleted")
    
    # Delete all orders for this user first
    orders = db.query(Order).filter(Order.user_id == user_id).all()
    for order in orders:
        db.delete(order)
    
    # Then delete the user
    db.delete(user)
    db.commit()
    
    return {"success": True, "message": f"{user.full_name} and {len(orders)} orders deleted successfully"}
```

## Solution 3: Force Delete Endpoint
Add a new endpoint for force deletion:

```python
@router.delete("/force-delete-user/{user_id}")
def force_delete_user(user_id: int, db: Session = Depends(get_db), current_user: User = Depends(role_checker(["superadmin"]))):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    if user.role not in ["user", "admin"]:
        raise HTTPException(status_code=403, detail="Only Admin or SuperAdmin can be deleted")
    
    # Get order count for response
    order_count = db.query(Order).filter(Order.user_id == user_id).count()
    
    # Delete all orders for this user first
    orders = db.query(Order).filter(Order.user_id == user_id).all()
    for order in orders:
        db.delete(order)
    
    # Then delete the user
    db.delete(user)
    db.commit()
    
    return {
        "success": True, 
        "message": f"{user.full_name} and {order_count} orders deleted successfully"
    }
```

## Solution 4: Check Orders Endpoint
Add endpoint to check if user has orders:

```python
@router.get("/user-orders/{user_id}")
def get_user_orders(user_id: int, db: Session = Depends(get_db), current_user: User = Depends(role_checker(["superadmin"]))):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    order_count = db.query(Order).filter(Order.user_id == user_id).count()
    
    return {
        "user_id": user_id,
        "user_name": user.full_name,
        "orders_count": order_count,
        "has_orders": order_count > 0
    }
```

## Recommended Implementation
1. Use **Solution 1** (Cascade Delete) for the main delete endpoint
2. Add **Solution 3** (Force Delete) as a backup option
3. Add **Solution 4** (Check Orders) for frontend validation

## Database Migration
If you choose Solution 1, you'll need to update your database schema:

```sql
-- Drop existing foreign key constraint
ALTER TABLE orders DROP FOREIGN KEY orders_ibfk_1;

-- Add new foreign key constraint with CASCADE DELETE
ALTER TABLE orders 
ADD CONSTRAINT orders_ibfk_1 
FOREIGN KEY (user_id) REFERENCES users(id) 
ON DELETE CASCADE;
```

## Testing
After implementing, test with:
1. User with no orders - should delete normally
2. User with orders - should delete user and orders
3. Superadmin user - should return 403 error
4. Non-existent user - should return 404 error


