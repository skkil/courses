% ch03_axis.m  Eigenvectors by eig, and the axis of two turns
A = [1.5 1; 0.5 1];  [P, D] = eig(A);     % columns of P: eigenvectors of length 1
fprintf('%.4f with (%.4f, %.4f)\n', [diag(D)'; P(1,:)./P(2,:); 1 1])
X = [1 0 0; 0 0 -1; 0 1 0];               % quarter turn about the x-axis
Z = [0 -1 0; 1 0 0; 0 0 1];               % quarter turn about the z-axis
R = Z*X;  [P, D] = eig(R);                % first X, then Z
[m, k] = min(abs(diag(D) - 1));           % the column with the eigenvalue 1
a = real(P(:,k));  theta = 180*acos((trace(R) - 1)/2)/pi;
fprintf('axis (%.4f, %.4f, %.4f), angle %.4f degrees\n', a/a(1), theta)
