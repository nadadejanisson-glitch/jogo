using UnityEngine;

[RequireComponent(typeof(Rigidbody2D))]
public sealed class PlayerController2D : MonoBehaviour
{
    [Header("Movement")]
    [SerializeField] private float moveSpeed = 6f;
    [SerializeField] private float jumpForce = 12f;
    [SerializeField] private LayerMask groundLayer;
    [SerializeField] private Transform groundCheck;
    [SerializeField] private float groundCheckRadius = 0.15f;

    [Header("Combat")]
    [SerializeField] private float attackCooldown = 0.35f;
    [SerializeField] private int attackDamage = 10;
    [SerializeField] private Transform attackPoint;
    [SerializeField] private float attackRadius = 0.65f;
    [SerializeField] private LayerMask enemyLayer;

    private Rigidbody2D body;
    private float moveInput;
    private float nextAttackTime;
    private bool jumpQueued;
    private bool attackQueued;
    private bool facingRight = true;

    public bool IsGrounded { get; private set; }
    public bool IsAttacking { get; private set; }

    private void Awake() => body = GetComponent<Rigidbody2D>();

    private void Update()
    {
        IsGrounded = groundCheck != null &&
            Physics2D.OverlapCircle(groundCheck.position, groundCheckRadius, groundLayer);

#if UNITY_EDITOR || UNITY_STANDALONE
        moveInput = Input.GetAxisRaw("Horizontal");
        if (Input.GetButtonDown("Jump")) Jump();
        if (Input.GetButtonDown("Fire1")) Attack();
#endif
        if (moveInput > 0.01f && !facingRight) Flip();
        else if (moveInput < -0.01f && facingRight) Flip();

        if (attackQueued)
        {
            attackQueued = false;
            PerformAttack();
        }
    }

    private void FixedUpdate()
    {
        body.velocity = new Vector2(moveInput * moveSpeed, body.velocity.y);
        if (jumpQueued)
        {
            jumpQueued = false;
            if (IsGrounded) body.velocity = new Vector2(body.velocity.x, jumpForce);
        }
    }

    public void SetMoveInput(float value) => moveInput = Mathf.Clamp(value, -1f, 1f);
    public void StopMoving() => moveInput = 0f;
    public void Jump() => jumpQueued = true;
    public void Attack() => attackQueued = true;

    private void PerformAttack()
    {
        if (Time.time < nextAttackTime) return;
        nextAttackTime = Time.time + attackCooldown;
        IsAttacking = true;
        if (attackPoint != null)
        {
            Collider2D[] hits = Physics2D.OverlapCircleAll(attackPoint.position, attackRadius, enemyLayer);
            foreach (Collider2D hit in hits)
            {
                EnemyHealth enemy = hit.GetComponentInParent<EnemyHealth>();
                if (enemy != null) enemy.TakeDamage(attackDamage);
            }
        }
        CancelInvoke(nameof(EndAttack));
        Invoke(nameof(EndAttack), 0.15f);
    }

    private void EndAttack() => IsAttacking = false;

    private void Flip()
    {
        facingRight = !facingRight;
        Vector3 scale = transform.localScale;
        scale.x = Mathf.Abs(scale.x) * (facingRight ? 1f : -1f);
        transform.localScale = scale;
    }

    private void OnDrawGizmosSelected()
    {
        if (groundCheck != null) Gizmos.DrawWireSphere(groundCheck.position, groundCheckRadius);
        if (attackPoint != null) Gizmos.DrawWireSphere(attackPoint.position, attackRadius);
    }
}
